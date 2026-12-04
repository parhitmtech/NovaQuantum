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
// analysis cannot tell is reported as unknown, never guessed. 
//
// Then the function's peak: the most bytes alive at once, from each tensor's lifetime (PeakFinder, below):
//
//      peak if freed at last use: 16*%arg0^2 bytes, at line 15 (alive: line 12, line 15)
//
// "If": the interpreter frees a tensor at its last use, but a natively compiled program does not free tensors yet
// (docs/DESIGN.md, C4), so it needs more. This is M1 of docs/MEMORY_BUDGETS.md, parts 1 to 3.
#include "Nova/Passes.h"

#include <string>

#include "Nova/NovaOps.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/BuiltinOps.h"
#include "mlir/Interfaces/LoopLikeInterface.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"
#include "mlir/Interfaces/CallInterfaces.h"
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
    // time, or one could be 1, so the result is unknown rather than a guess.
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

    // One program point: the bytes alive there, the op there, and the ops that made the tensors alive
    struct Point
    {
        SizeExpr bytes;
        Operation* at;
        SmallVector<Operation*> live;
    };

    // A function's peak: the points it may be at, none of them below another for every size (which is largest depends on
    // the sizes given), or why it cannot be told
    struct Peak 
    {
        std::vector<Point> points;
        std::string unknown;  // empty when the peak is known
    };

    // Lifetimes and the peak (docs/MEMORY_BUDGETS.md, 5.2 and 5.3), taking each tensor to be alive from the op that makes
    // it to its last use. The analysis goes through each block in order, keeping the tensors alive; an op with regions (a
    // loop, an if) is the same walk inside, on top of what is alive outside. A loop's body is walked once: what one
    // iteration frees, the next reuses, so the peak of one iteration is the loop's.
    //
    // It follows a tensor through nova ops and func.return only. A tensor handed to anything else (an scf.yield that
    // carries it to the next iteration, a call) could live on where the analysis does not look, and a call allocates
    // memory of its own, so either makes the peak unknown for now. The function's tensor arguments are the caller's
    // memory and are not counted.
    class PeakFinder
    {
        public:
            explicit PeakFinder(Shapes& shapes) : shapes(shapes) {}

            Peak run(func::FuncOp f)
            {
                Peak peak;
                if (!f.getBody().hasOneBlock())
                {
                    peak.unknown = where(f.getLoc()) + ": a function with more than one block";
                    return peak;
                }
                walk(f.getBody().front(), {}, SizeExpr::constant(0), peak);
                return peak;
            }

        private:
            struct Buffer 
            {
                SizeExpr bytes;
                Operation* made;        // the op that made it
                Operation* lastUse;     // in the block it was made in: it is freed after this op
            };

            // The op in block that holds v's last use (an op with regions holds the uses inside it), or null if v is handed
            // to an op this part does not follow
            static Operation* lastUse(Value v, Block& block)
            {
                Operation* last = v.getDefiningOp();
                for (Operation* user : v.getUsers())
                {
                    if (!isa_and_nonnull<nova::NovaDialect>(user->getDialect()) && !isa<func::ReturnOp>(user)) return nullptr;
                    Operation* in = block.findAncestorOpInBlock(*user);
                    if (last->isBeforeInBlock(in)) last = in;
                }
                return last;
            }

            // The points of block's ops, with outerBytes alive outside it (made by outerLive)
            void walk(Block& block, ArrayRef<Operation*> outerLive, const SizeExpr& outerBytes, Peak& peak)
            {
                SmallVector<Buffer> live;
                for (Operation& op : block)
                {
                    if (!peak.unknown.empty()) return;
                    if (isa<CallOpInterface>(op))
                    {
                        peak.unknown = where(op.getLoc()) + ": a call, whose memory is not counted yet";
                        return;
                    }
                    // What is alive before op: outside the block, then in it
                    SizeExpr bytes = outerBytes;
                    SmallVector<Operation*> ops(outerLive);
                    for (const Buffer& b : live)
                    {
                        bytes = bytes + b.bytes;
                        ops.push_back(b.made);
                    }
                    // Inside op's regions, everything alive here stays alive
                    for (Region& region : op.getRegions())
                    {
                        for (Block& inner : region) walk(inner, ops, bytes, peak);
                    }
                    // While op runs, its operands are alive and its results are made: both count
                    for (Value v : allocated(&op))
                    {
                        std::optional<SizeExpr> size = shapes.bytes(v);
                        if (!size)
                        {
                            peak.unknown = where(op.getLoc()) + ": a tensor whose size is unknown";
                            return;
                        }
                        Operation* last = lastUse(v, block);
                        if (!last)
                        {
                            peak.unknown = where(op.getLoc()) + ": a tensor used by a call, a loop or an if, not followed yet";
                            return;
                        }
                        bytes = bytes + *size;
                        ops.push_back(&op);
                        live.push_back({*size, &op, last});
                    }
                    add(peak, {bytes, &op, ops});
                    // A tensor whose last use was op is freed now
                    llvm::erase_if(live, [&](const Buffer& b) { return b.lastUse == &op; });
                }
            }

            // The sizes of the tensors alive at p
            SmallVector<SizeExpr> sizes(const Point& p)
            {
                SmallVector<SizeExpr> out;
                for (Operation* op : p.live) out.push_back(*shapes.bytes(allocated(op).front()));
                return out;
            }

            // Whether a is at least b whatever the sizes turn out to be: their difference is a known number, or a has
            // tensors of all of b's sizes (any others it has only add to it). The formulas alone cannot say more: n is not
            // negative where a tensor has n rows, but it can be where one has 10 - n.
            bool covers(const Point& a, const Point& b)
            {
                if (std::optional<int64_t> more = (a.bytes - b.bytes).value()) return *more >= 0;
                SmallVector<SizeExpr> left = sizes(a);
                for (const SizeExpr& size : sizes(b))
                {
                    auto same = llvm::find(left, size);
                    if (same == left.end()) return false;
                    left.erase(same);
                }
                return true;
            }

            // Keeps p unless a point already kept covers it, and drops the points p covers. Of equal points, the first
            // stays.
            void add(Peak& peak, Point p)
            {
                for (const Point& q : peak.points)
                {
                    if (covers(q, p)) return;
                }
                llvm::erase_if(peak.points, [&](const Point& q) { return covers(p, q); });
                peak.points.push_back(std::move(p));
            }

            Shapes& shapes;
    };

    // "8*%arg0^2 bytes, at line 13 (alive: line 11, line 13)"
    void printPoint(llvm::raw_ostream& os, const Point& p, const nova::Symbols& symbols)
    {
        p.bytes.print(os, symbols);
        os << " bytes, at " << where(p.at->getLoc()) << " (alive: ";
        for (size_t i = 0; i < p.live.size(); i++) os << (i ? ", " : "") << where(p.live[i]->getLoc());
        os << ")";
    }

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

                Peak peak = PeakFinder(shapes).run(f);
                llvm::errs() << "  peak if freed at last use: ";
                if (!peak.unknown.empty())
                {
                    llvm::errs() << "unknown, " << peak.unknown << "\n";
                }
                else if (peak.points.size() == 1)
                {
                    printPoint(llvm::errs(), peak.points[0], symbols);
                    llvm::errs() << "\n";
                }
                else
                {
                    llvm::errs() << "the largest of\n";
                    for (const Point& p : peak.points)
                    {
                        llvm::errs() << "    ";
                        printPoint(llvm::errs(), p, symbols);
                        llvm::errs() << "\n";
                    }
                }
            }
        }
    };
}

std::unique_ptr<Pass> nova::createMemoryReportPass() { return std::make_unique<MemoryReport>(); }

void nova::registerAnalysisPasses()
{
    registerPass([] { return nova::createMemoryReportPass(); });
}