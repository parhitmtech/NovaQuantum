// --nova-memory-report: what each function allocates, to stderr, one function after another in module order:
//
//   nova-memory @main: 2 tensors allocated
//      line 12: nova.zeros
//      line 15: nova.matmul (in a loop)
//
// An allocation is a result an op declares MemAlloc on (NovaOps.td), found through MemoryEffectOpInterface, so a new
// op that makes tensors is counted with no change here. One in a loop runs every iteration. This is the first part
// of M1 (docs/MEMORY_BUDGETS.md); sizes, lifetimes and the peak come next.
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

using namespace mlir;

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

    struct MemoryReport : PassWrapper<MemoryReport, OperationPass<ModuleOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(MemoryReport)
        
        StringRef getArgument() const override { return "nova-memory-report"; }
        StringRef getDescription() const override { return "Print the tensors each function allocates"; }

        void runOnOperation() override
        {
            // A module pass, so functions report in order (a function pass may run them in parallel)
            for (auto f : getOperation().getOps<func::FuncOp>())
            {
                SmallVector<std::string> lines;
                f.walk([&](Operation* op) {
                    for (Value v : allocated(op))
                    {
                    (void)v;  // the value itself is what part 2 gives a size
                    std::string line = "  " + where(op->getLoc()) + ": " + op->getName().getStringRef().str();
                    if (op->getParentOfType<LoopLikeOpInterface>()) line += " (in a loop)";
                    lines.push_back(line);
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