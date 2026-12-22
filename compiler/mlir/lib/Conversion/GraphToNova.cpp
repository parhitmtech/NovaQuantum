// --convert-graph-to-nova (docs/GRAPH_IR.md): graph ops become nova ops, so a graph runs on Nova's runtime, and everything
// after (autodiff, fusion, reference counting) sees nova ops only. It first tidies the graphs, while their ops are still
// pure: each op's rewrites, then equal ops merged into one. After lowering that is no longer allowed, since every nova op
// makes a tensor of its own.
//
// The border needs care, because a value never changes and a Nova tensor can:
//   - graph.import is the tensor itself when nothing in the function can write a tensor, and a copy otherwise, so a
//     later nova.set cannot reach the value;
//   - graph.export is the value's own tensor when nothing else can see it: a nova op made it, and the export is its only
//     use, in the same block (in a loop, one value could be exported many times). Otherwise it is a copy, so changing the
//     export changes neither the value, nor another export of it, nor the tensor imported.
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

namespace
{
    bool isGraphOp(Operation* op) { return llvm::isa<graph::GraphDialect>(op->getDialect()); }

    // Whether anything in fn can change a tensor: an op that writes one, or writes without saying what, or a call
    bool mayWriteTensors(Operation* fn)
    {
        return fn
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
        using OpConversionPattern::OpConversionPattern;
        LogicalResult matchAndRewrite(graph::ImportOp op, OpAdaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            Value tensor = adaptor.getTensor();
            if (mayWriteTensors(op->getParentOfType<func::FuncOp>())) tensor = copy(rewriter, op.getLoc(), tensor);
            rewriter.replaceOp(op, tensor);
            return success();
        }
    };

    struct Export : OpConversionPattern<graph::ExportOp>
    {
        using OpConversionPattern::OpConversionPattern;
        LogicalResult matchAndRewrite(graph::ExportOp op, OpAdaptor adaptor, ConversionPatternRewriter& rewriter) const override
        {
            Value tensor = adaptor.getValue();
            Operation* maker = op.getValue().getDefiningOp();
            bool own = maker && !llvm::isa<graph::ImportOp>(maker) && op.getValue().hasOneUse() &&
                       maker->getBlock() == op->getBlock();
            if (!own) tensor = copy(rewriter, op.getLoc(), tensor);
            rewriter.replaceOp(op, tensor);
            return success();
        }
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
                if (isGraphOp(op)) ops.push_back(op);
            });
            if (ops.empty()) return;

            // A graph value is made by a graph op and used only by graph ops, so it never crosses a function or a loop
            // (R1); and Nova's runtime holds doubles only
            for (Operation* op : ops)
            {
                for (Value result : op->getResults())
                {
                    auto type = llvm::dyn_cast<RankedTensorType>(result.getType());
                    if (!type) continue;
                    if (!type.getElementType().isF64())
                    {
                        op->emitError("graph tensors of ") << type.getElementType() << " cannot run yet, only of f64";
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
                if (isGraphOp(op)) ops.push_back(op);
            });
            for (Operation* op : llvm::reverse(ops))  // what no one uses any more, users before what they use
            {
                if (isPure(op) && op->use_empty()) op->erase();
            }

            // Lower
            TypeConverter types;
            types.addConversion([](Type type) { return type; });
            types.addConversion([](RankedTensorType type) -> Type {
                return nova::TensorType::get(type.getContext(), type.getElementType());
            });
            ConversionTarget target(*context);
            target.addIllegalDialect<graph::GraphDialect>();
            target.markUnknownOpDynamicallyLegal([](Operation*) { return true; });
            RewritePatternSet patterns(context);
            patterns.add<Import, Export, RowWise<graph::AddOp, nova::AddOp>, RowWise<graph::SubOp, nova::SubOp>,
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
