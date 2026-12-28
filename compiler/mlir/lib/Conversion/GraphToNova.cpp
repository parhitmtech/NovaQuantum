// --convert-graph-to-nova (docs/GRAPH_IR.md): graph ops become nova ops, so a graph runs on Nova's runtime, and everything
// after (autodiff, fusion, reference counting) sees nova ops only. It first tidies the graphs, while their ops are still
// pure: each op's rewrites, then equal ops merged into one. After lowering that is no longer allowed, since every nova op
// makes a tensor of its own.
//
// The border needs care, because a value never changes and a Nova tensor can:
//   - graph.import is the tensor itself when nothing can write a tensor while the graph still reads it (from the import
//     to the last graph op that depends on it), and a copy otherwise, so a nova.set in between cannot reach the value;
//   - graph.export is the value's own tensor when no one can tell: a graph op made it, in the same block (in a loop, one
//     value could be exported many times), and either every use of the export only reads it, or it is the value's only
//     export and nothing can write a tensor while the graph still reads the value. Otherwise it is a copy, so changing
//     the export changes neither the value, nor another export of it, nor the tensor imported.
#include "Graph/GraphOps.h"
#include "Nova/NovaOps.h"
#include "Nova/Passes.h"
#include "mlir/Dialect/Arith/IR/Arith.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/OperationSupport.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Transforms/DialectConversion.h"
#include "mlir/Transforms/GreedyPatternRewriteDriver.h"

using namespace mlir;

// Whether anything in op can change a tensor: an op that writes one, or writes without saying what, or a call
bool nova::mayWriteTensors(Operation* op)
{
    return op
        ->walk([](Operation* op) {
            if (llvm::isa<func::CallOp>(op)) return WalkResult::interrupt();
            auto effects = llvm::dyn_cast<MemoryEffectOpInterface>(op);
            if (!effects) return WalkResult::advance();
            SmallVector<MemoryEffects::EffectInstance> list;
            effects.getEffects(list);
            for (const MemoryEffects::EffectInstance& effect : list)
            {
                if (!llvm::isa<MemoryEffects::Write>(effect.getEffect())) continue;
                if (llvm::isa<nova::RuntimeErrorResource>(effect.getResource())) continue;  // stopping is not writing
                Value value = effect.getValue();
                if (!value || llvm::isa<nova::TensorType>(value.getType())) return WalkResult::interrupt();
            }
            return WalkResult::advance();
        })
        .wasInterrupted();
}

namespace
{
    bool isGraphOp(Operation* op) { return llvm::isa<graph::GraphDialect>(op->getDialect()); }

    // Whether op is in a function --nova-graph-loops wrote, whose graph ops become loops instead (R4)
    bool compiled(Operation* op)
    {
        auto f = op->getParentOfType<func::FuncOp>();
        return f && f->hasAttr("nova.graph_loops");
    }

    // Whether something may write a tensor, from the op from on, while value's tensor is still read: an op between from
    // and the last graph op that reads it, in from's block (an op in a region counts as the op that holds it, a loop say,
    // with everything in it). Lowered, value's tensor is read by its graph users, and by those of a broadcast of it, which
    // may take the row as it is (rowTaken); every other graph op makes a tensor of its own.
    bool writtenWhileRead(Operation* from, Value value)
    {
        SmallVector<Operation*> readers;
        for (Operation* user : value.getUsers())
        {
            readers.push_back(user);
            if (llvm::isa<graph::BroadcastRowsOp>(user)) llvm::append_range(readers, user->getUsers());
        }
        Block* block = from->getBlock();
        Operation* last = from;
        for (Operation* reader : readers)
        {
            if (!isGraphOp(reader) || llvm::isa<graph::ExportOp>(reader)) continue;
            Operation* at = block->findAncestorOpInBlock(*reader);
            if (!at) return true;
            if (last->isBeforeInBlock(at)) last = at;
        }
        for (Operation* op = from->getNextNode(); op != last->getNextNode(); op = op->getNextNode())
        {
            if (nova::mayWriteTensors(op)) return true;
        }
        return false;
    }

    // Whether every use of an export only reads it: a nova op that writes neither it nor a tensor it does not name.
    // Anything else could change it, or pass it on to what does (a call, a return, a select, a loop's yield).
    bool onlyRead(graph::ExportOp op)
    {
        return llvm::all_of(op->getUsers(), [&](Operation* user) {
            auto effects = llvm::dyn_cast<MemoryEffectOpInterface>(user);
            if (!effects || !llvm::isa<nova::NovaDialect>(user->getDialect())) return false;
            SmallVector<MemoryEffects::EffectInstance> list;
            effects.getEffects(list);
            return llvm::none_of(list, [&](const MemoryEffects::EffectInstance& effect) {
                if (!llvm::isa<MemoryEffects::Write>(effect.getEffect())) return false;
                if (llvm::isa<nova::RuntimeErrorResource>(effect.getResource())) return false;  // stopping is not writing
                return !effect.getValue() || effect.getValue() == op.getResult();
            });
        });
    }

    // Whether an export can hand over its value's own tensor. A graph op must have made it (an import's is the program's),
    // in the export's block (in a loop, one value could be exported many times). Then exports that are only read share
    // it, as nothing changes it; and one that may be written has it if it is the value's only export and nothing can
    // write the tensor while the graph still reads the value.
    bool owns(graph::ExportOp op)
    {
        Value value = op.getValue();
        Operation* maker = value.getDefiningOp();
        if (!maker || llvm::isa<graph::ImportOp>(maker) || maker->getBlock() != op->getBlock()) return false;
        if (onlyRead(op)) return true;
        auto exports = llvm::count_if(value.getUsers(), [](Operation* user) { return llvm::isa<graph::ExportOp>(user); });
        return exports == 1 && !writtenWhileRead(op, value);
    }

    // A copy of a Nova tensor, bit for bit: x * 1.0 is x for every double
    Value copy(OpBuilder& builder, Location loc, Value tensor)
    {
        Value one = builder.create<arith::ConstantOp>(loc, builder.getF64FloatAttr(1.0));
        return builder.create<nova::ScaleOp>(loc, tensor.getType(), tensor, one);
    }

    // A graph op whose nova op takes the same operands
    template <typename From, typename To>
    struct Direct : OpConversionPattern<From>
    {
        using OpConversionPattern<From>::OpConversionPattern;
        LogicalResult matchAndRewrite(From op, typename From::Adaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            Type type = this->getTypeConverter()->convertType(op->getResult(0).getType());
            rewriter.replaceOpWithNewOp<To>(op, TypeRange{type}, adaptor.getOperands());
            return success();
        }
    };

    // The row an add or a sub can take as it is, instead of operand side's broadcast of it to the other operand's shape:
    // Nova's add takes a row on either side (+ commutes, exactly), its sub on the right only. None if there is none.
    Value rowTaken(Operation* op, unsigned side)
    {
        if (!llvm::isa<graph::AddOp>(op) && !(llvm::isa<graph::SubOp>(op) && side == 1)) return {};
        auto row = op->getOperand(side).getDefiningOp<graph::BroadcastRowsOp>();
        return row && row.getLike() == op->getOperand(1 - side) ? row.getRow() : Value();
    }

    // add and sub, with a broadcast row as the row itself
    template <typename From, typename To>
    struct RowWise : OpConversionPattern<From>
    {
        using OpConversionPattern<From>::OpConversionPattern;
        LogicalResult matchAndRewrite(From op, typename From::Adaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            Type type = this->getTypeConverter()->convertType(op.getResult().getType());
            Value lhs = adaptor.getLhs(), rhs = adaptor.getRhs();
            if (Value row = rowTaken(op, 1)) rhs = rewriter.getRemappedValue(row);
            else if (Value row = rowTaken(op, 0)) lhs = rewriter.getRemappedValue(row);
            rewriter.replaceOpWithNewOp<To>(op, TypeRange{type}, ValueRange{lhs, rhs});
            return success();
        }
    };

    // A broadcast row, unless every op that uses it takes the row itself
    struct BroadcastRows : OpConversionPattern<graph::BroadcastRowsOp>
    {
        using OpConversionPattern::OpConversionPattern;
        LogicalResult matchAndRewrite(graph::BroadcastRowsOp op, OpAdaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            bool needed = llvm::any_of(op->getUses(), [](OpOperand& use) {
                unsigned side = use.getOperandNumber();
                Operation* user = use.getOwner();
                return side > 1 || !rowTaken(user, side) || (side == 0 && rowTaken(user, 1));  // one side's row is taken
            });
            if (needed)
                rewriter.replaceOpWithNewOp<nova::BroadcastRowsOp>(op, getTypeConverter()->convertType(op.getType()),
                                                                  adaptor.getRow(), adaptor.getLike());
            else rewriter.eraseOp(op);
            return success();
        }
    };

    // zeros and ones: Nova's take every size, so the ones the type knows become constants
    template <typename From, typename To>
    struct Fill : OpConversionPattern<From>
    {
        using OpConversionPattern<From>::OpConversionPattern;
        LogicalResult matchAndRewrite(From op, typename From::Adaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            RankedTensorType type = op.getResult().getType();
            SmallVector<Value> sizes;
            ValueRange given = adaptor.getSizes();
            for (int64_t n : type.getShape())
            {
                if (ShapedType::isDynamic(n))
                {
                    sizes.push_back(given.front());
                    given = given.drop_front();
                }
                else sizes.push_back(rewriter.create<arith::ConstantIndexOp>(op.getLoc(), n));
            }
            rewriter.replaceOpWithNewOp<To>(op, this->getTypeConverter()->convertType(type), sizes);
            return success();
        }
    };

    struct Import : OpConversionPattern<graph::ImportOp>
    {
        Import(const TypeConverter& types, MLIRContext* context, const llvm::DenseSet<Operation*>& copied)
            : OpConversionPattern(types, context), copied(copied) {}

        LogicalResult matchAndRewrite(graph::ImportOp op, OpAdaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            Value tensor = adaptor.getTensor();
            if (copied.contains(op)) tensor = copy(rewriter, op.getLoc(), tensor);
            rewriter.replaceOp(op, tensor);
            return success();
        }

        const llvm::DenseSet<Operation*>& copied;  // those writtenWhileRead finds, before lowering changes the graph
    };

    struct Export : OpConversionPattern<graph::ExportOp>
    {
        Export(const TypeConverter& types, MLIRContext* context, const llvm::DenseSet<Operation*>& copied)
            : OpConversionPattern(types, context), copied(copied) {}

        LogicalResult matchAndRewrite(graph::ExportOp op, OpAdaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            Value tensor = adaptor.getValue();
            if (copied.contains(op)) tensor = copy(rewriter, op.getLoc(), tensor);
            rewriter.replaceOp(op, tensor);
            return success();
        }

        const llvm::DenseSet<Operation*>& copied;  // those owns refuses
    };

    // Equal pure graph ops in one block become the first of them
    void mergeEqualOps(Operation* root)
    {
        root->walk([](Block* block) {
            llvm::DenseMap<llvm::hash_code, SmallVector<Operation*, 1>> seen;
            for (Operation& op : llvm::make_early_inc_range(*block))
            {
                if (!isGraphOp(&op) || !isPure(&op)) continue;
                llvm::hash_code hash = OperationEquivalence::computeHash(&op, OperationEquivalence::directHashValue,
                                                                         OperationEquivalence::ignoreHashValue,
                                                                         OperationEquivalence::IgnoreLocations);
                Operation* same = nullptr;
                for (Operation* earlier : seen[hash])
                {
                    if (OperationEquivalence::isEquivalentTo(earlier, &op, OperationEquivalence::IgnoreLocations))
                    {
                        same = earlier;
                        break;
                    }
                }
                if (!same)
                {
                    seen[hash].push_back(&op);
                    continue;
                }
                op.replaceAllUsesWith(same);
                op.erase();
            }
        });
    }

    struct GraphToNova : PassWrapper<GraphToNova, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphToNova)

        StringRef getArgument() const override { return "convert-graph-to-nova"; }
        StringRef getDescription() const override { return "Tidy the graphs, then lower graph ops to nova ops"; }
        void getDependentDialects(DialectRegistry& registry) const override
        {
            registry.insert<nova::NovaDialect, arith::ArithDialect>();
        }

        void runOnOperation() override
        {
            ModuleOp module = getOperation();
            MLIRContext* context = &getContext();
            SmallVector<Operation*> ops;
            module.walk([&](Operation* op) {
                if (isGraphOp(op) && !compiled(op)) ops.push_back(op);
            });
            if (ops.empty()) return;

            // A graph value is made by a graph op and used only by graph ops, so it never crosses a function or a loop
            // (R1); Nova's runtime holds matrices of doubles only, and has R1's ops only: the rest run through linalg
            for (Operation* op : ops)
            {
                bool runtimeHasIt = llvm::isa<graph::ImportOp, graph::ExportOp, graph::ZerosOp, graph::OnesOp, graph::AddOp,
                                              graph::SubOp, graph::MulOp, graph::DivOp, graph::ReluOp, graph::SigmoidOp,
                                              graph::TanhOp, graph::MulScalarOp, graph::AddScalarOp, graph::BroadcastRowsOp,
                                              graph::TransposeOp, graph::SumRowsOp, graph::MseLossOp>(op) ||
                                    (llvm::isa<graph::MatmulOp>(op) &&
                                     llvm::cast<RankedTensorType>(op->getResult(0).getType()).getRank() == 2);
                if (!runtimeHasIt)
                {
                    op->emitError() << op->getName() << " is not on Nova's runtime: --convert-graph-to-linalg runs it";
                    return signalPassFailure();
                }
                for (Value result : op->getResults())
                {
                    auto type = llvm::dyn_cast<RankedTensorType>(result.getType());
                    if (!type) continue;
                    if (!type.getElementType().isF64())
                    {
                        op->emitError("graph tensors of ") << type.getElementType()
                                                            << " are not on Nova's runtime, which holds f64: "
                                                               "--convert-graph-to-linalg runs them";
                        return signalPassFailure();
                    }
                    for (Operation* user : result.getUsers())
                    {
                        if (!isGraphOp(user))
                        {
                            user->emitError("uses a graph value outside the graph: graph.export it first");
                            return signalPassFailure();
                        }
                    }
                }
            }

            // Tidy: each op's rewrites (GraphOps.cpp), then merging; the graph ops only
            RewritePatternSet tidy(context);
            for (RegisteredOperationName name : context->getRegisteredOperations())
            {
                if (name.getDialectNamespace() == graph::GraphDialect::getDialectNamespace())
                    name.getCanonicalizationPatterns(tidy, context);
            }
            FrozenRewritePatternSet frozen(std::move(tidy));
            GreedyRewriteConfig config;
            config.strictMode = GreedyRewriteStrictness::ExistingAndNewOps;
            (void)applyOpPatternsGreedily(ops, frozen, config);
            mergeEqualOps(module);
            ops.clear();
            module.walk([&](Operation* op) {
                if (isGraphOp(op) && !compiled(op)) ops.push_back(op);
            });
            for (Operation* op : llvm::reverse(ops))  // what no one uses any more, users before what they use
            {
                if (isPure(op) && op->use_empty()) op->erase();
            }

            // Lower
            llvm::DenseSet<Operation*> copied;
            module.walk([&](Operation* op) {
                auto import = llvm::dyn_cast<graph::ImportOp>(op);
                auto exported = llvm::dyn_cast<graph::ExportOp>(op);
                if ((import && writtenWhileRead(import, import.getResult())) || (exported && !owns(exported)))
                    copied.insert(op);
            });
            TypeConverter types;
            types.addConversion([](Type type) { return type; });
            types.addConversion([](RankedTensorType type) -> Type {
                return nova::TensorType::get(type.getContext(), type.getElementType());
            });
            ConversionTarget target(*context);
            target.addDynamicallyLegalDialect<graph::GraphDialect>([](Operation* op) { return compiled(op); });
            target.markUnknownOpDynamicallyLegal([](Operation*) { return true; });
            RewritePatternSet patterns(context);
            patterns.add<Import, Export>(types, context, copied);
            patterns.add<RowWise<graph::AddOp, nova::AddOp>, RowWise<graph::SubOp, nova::SubOp>,
                         Direct<graph::MulOp, nova::MulOp>, Direct<graph::DivOp, nova::DivOp>,
                         Direct<graph::ReluOp, nova::ReluOp>, Direct<graph::SigmoidOp, nova::SigmoidOp>,
                         Direct<graph::TanhOp, nova::TanhOp>, Direct<graph::MulScalarOp, nova::ScaleOp>,
                         Direct<graph::AddScalarOp, nova::AddScalarOp>, BroadcastRows,
                         Direct<graph::MatmulOp, nova::MatmulOp>, Direct<graph::TransposeOp, nova::TransposeOp>,
                         Direct<graph::SumRowsOp, nova::SumRowsOp>, Direct<graph::MseLossOp, nova::MseLossOp>,
                         Fill<graph::ZerosOp, nova::ZerosOp>, Fill<graph::OnesOp, nova::OnesOp>>(types, context);
            if (failed(applyPartialConversion(module, target, std::move(patterns)))) signalPassFailure();
        }
    };
}  // namespace

std::unique_ptr<Pass> nova::createConvertGraphToNovaPass() { return std::make_unique<GraphToNova>(); }
