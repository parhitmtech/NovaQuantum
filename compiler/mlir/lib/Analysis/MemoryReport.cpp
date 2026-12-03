// --nova-memory-report: what each function allocates, to stderr, one function after another in module order:
//
//   nova-memory @main: 2 tensors allocated
//      line 12: nova.zeros: 8*%arg0^2 bytes
//      line 15: nova.matmul (in a loop): 8*%arg0*%arg1 bytes
//
// An allocation is a result an op declares MemAlloc on (NovaOps.td), found through MemoryEffectOpInterface, so a new
// op that makes tensors is counted with no change here. One in a loop runs every iteration. 
// 
// Each allocation's size is a formula in the values the analysis cannot evaluate (SizeExpr.h), from its shape: the
// sizes given to zeros and ones, and the rules each op follows for its result's shape (Shapes, below). A size the 
// analysis cannot tell is reported as unknown, never guessed. This is M1 of docs/MEMORY_BUDGETS.md, parts 1 and 2;
// lifetimes and the peak come next.
#include "Nova/Passes.h"

#include <string>

#include "Nova/NovaOps.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Interfaces/LoopLikeInterface.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"
#include "mlir/Pass/Pass.h"
#include "mlir/Pass/PassRegistry.h"
#include "llvm/Support/raw_ostream.h"
#include "SizeExpr.h"
#include "mlir/Dialect/Arith/IR/Arith.h"

using namespace mlir;
using nova::SizeExpr;

namespace
{
    // The values op allocates: its own results that it declares a MemAlloc effect on
    SmallVector<Value> allocated(Operation* op)
    {
        SmallVector<Value> out;
        auto effects = dyn_cast<MemoryEffectOpInterface>(op);
        if (!effects) return out;
        SmallVector<MemoryEffects::EffectInstance> list;
        effects.getEffects(list);
        for (MemoryEffects::EffectInstance& e : list)
        {
            if (isa<MemoryEffects::Allocate>(e.getEffect()))
            {
                if (Value v = e.getValue(); v && v.getDefiningOp() == op) out.push_back(v);
            }
        }
        return out;
    }

    // "line 12" for the first file-and-line inside loc (a location can be wrapped in a name, a call site or a fusion)
    std::string where(Location loc)
    {
        std::string out = "unknown line";
        loc->walk([&](Location inner){
            if (auto file = dyn_cast<FileLineColLoc>(inner))
            {
                out = "line " + std::to_string(file.getLine());
                return WalkResult::interrupt();
            }
            return WalkResult::advance();
        });
        return out;
    }

    // A tensor's dimensions, outermost first, each a formula; none when the analysis cannot tell
    using Dims = SmallVector<SizeExpr, 4>;
    using Shape = std::optional<Dims>;

    // NumPy broadcasting, as Nova's matmul batch dimensions and + / - with a row do it: dimensions lined up from the
    // right, equal ones stay, a 1 stretches to the other side's. Two different formulas (n and m) could be equal at run
    // time, or one could be 1, so the result is unknown rather than a guess/
    Shape broadcast(ArrayRef<SizeExpr> a, ArrayRef<SizeExpr> b)
    {
        size_t n = std::max(a.size(), b.size());
        Dims out(n, SizeExpr::constant(1));
        for (size_t i = 0; i < n; i++)
        {
            SizeExpr x = i < a.size() ? a[a.size() - 1- i] : SizeExpr::constant(1);
            SizeExpr y = i < b.size() ? b[b.size() - 1- i] : SizeExpr::constant(1);
            if (x == y || y.value() == 1)
            {
                out[n - 1- i] = x;
            }
            else if (x.value() == 1)
            {
                out[n - 1 - i] = y;
            }
            else 
            {
                return std::nullopt;
            }
        }
        return out;
    }

    // The shape analysis: each tensor value's shape, from the op that made it. Computed on demand and remembered, so a 
    // value used many times is analyzed once.
    class Shapes
    {
        public:
            explicit Shapes(nova::Symbols& symbols) : symbols(symbols) {}

            // An integer or index value as a formula: constants fold, casts and + - * are looked through, and anything else
            // (an argument, a value read from memory, a call's result) is a symbol
            SizeExpr integer(Value v)
            {
                if (auto c = v.getDefiningOp<arith::ConstantOp>())
                {
                    if (auto i = dyn_cast<IntegerAttr>(c.getValue())) return SizeExpr::constant(i.getValue().getSExtValue());
                }
                if (Operation* op = v.getDefiningOp())
                {
                    if (isa<arith::IndexCastOp, arith::IndexCastUIOp, arith::ExtSIOp, arith::ExtUIOp>(op))
                    {
                        return integer(op->getOperand(0));
                    }
                    if (isa<arith::AddIOp>(op)) return integer(op->getOperand(0)) + integer(op->getOperand(1));
                    if (isa<arith::SubIOp>(op)) return integer(op->getOperand(0)) - integer(op->getOperand(1));
                    if (isa<arith::MulIOp>(op)) return integer(op->getOperand(0)) * integer(op->getOperand(1));
                }
                return SizeExpr::symbol(symbols.id(v));
            }

            Shape shape(Value t)
            {
                if (auto it = cache.find(t); it != cache.end()) return it->second;
                Shape s = compute(t);
                cache[t] = s;
                return s;
            }

            // The bytes a tensor's elements take. Nova's runtime stores every element as a double (nova_runtime.c,
            // NovaTensor), so 8 bytes each whatever the element type. The tensor's header (rank, shape, strides) is a few
            // dozen bytes more and is not counted.
            std::optional<SizeExpr> bytes(Value t)
            {
                Shape s = shape(t);
                if (!s) return std::nullopt;
                SizeExpr total = SizeExpr::constant(8);
                for (const SizeExpr& d : *s) total = total * d;
                return total;
            }

        private:
            Shape compute(Value t)
            {
                Operation* op = t.getDefiningOp();
                if (!op) return std::nullopt;  // a function's argument or a loop's carried value: not known here
                if (isa<nova::ZerosOp, nova::OnesOp>(op))
                {
                    Dims dims;
                    for (Value size : op->getOperands()) dims.push_back(integer(size));
                    return dims;
                }
                if (auto mm = dyn_cast<nova::MatmulOp>(op))
                {
                    // (batch..., n, k) @ (batch..., k, m) is (batch..., n, m), the batch dimensions broadcast
                    Shape a = shape(mm.getLhs()), b = shape(mm.getRhs());
                    if (!a || !b || a->size() < 2 || b->size() < 2) return std::nullopt;
                    Shape batch = broadcast(ArrayRef<SizeExpr>(*a).drop_back(2), ArrayRef<SizeExpr>(*b).drop_back(2));
                    if (!batch) return std::nullopt;
                    batch->push_back((*a)[a->size() - 2]);
                    batch->push_back(b->back());
                    return batch;
                }
                if (isa<nova::AddOp, nova::SubOp, nova::MulOp, nova::DivOp>(op))
                {
                    Shape a = shape(op->getOperand(0)), b = shape(op->getOperand(1));
                    if (!a || !b) return std::nullopt;
                    return broadcast(*a, *b);
                }
                if (isa<nova::ScaleOp, nova::AddScalarOp>(op)) return shape(op->getOperand(0));  // the tensor's shape
                return std::nullopt;
            }

            nova::Symbols& symbols;
            llvm::DenseMap<Value, Shape> cache;
    };

    struct MemoryReport : PassWrapper<MemoryReport, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(MemoryReport)
        
        StringRef getArgument() const override { return "nova-memory-report"; }
        StringRef getDescription() const override { return "Print the tensors each function allocates, and their sizes"; }

        void runOnOperation() override
        {
            // A module pass, so functions report in order (a function pass may run them in parallel)
            for (auto f : getOperation().getOps<func::FuncOp>())
            {
                nova::Symbols symbols(f);  // one function's unknowns, names as the IR prints them
                Shapes shapes(symbols);
                SmallVector<std::string> lines;
                f.walk([&](Operation* op) {
                    for (Value v : allocated(op))
                    {
                        std::string line;
                        llvm::raw_string_ostream os(line);
                        os << "  " << where(op->getLoc()) << ": " << op->getName().getStringRef();
                        if (op->getParentOfType<LoopLikeOpInterface>()) os << " (in a loop)";
                        os << ": ";
                        if (std::optional<SizeExpr> size = shapes.bytes(v))
                        {
                            size->print(os, symbols);
                            os << " bytes";
                        }
                        else 
                        {
                            os << "size unknown";
                        }
                        lines.push_back(os.str());
                    }
                });
                if (lines.empty()) continue;
                llvm::errs() << "nova-memory @" << f.getSymName() << ": " << lines.size() << " tensor"
                             << (lines.size() == 1 ? "" : "s") << " allocated\n";
                for (const std::string& line : lines) llvm::errs() << line << "\n";
            }
        }
    };
}

std::unique_ptr<Pass> nova::createMemoryReportPass() { return std::make_unique<MemoryReport>(); }

void nova::registerAnalysisPasses()
{
    registerPass([] { return nova::createMemoryReportPass(); });
}