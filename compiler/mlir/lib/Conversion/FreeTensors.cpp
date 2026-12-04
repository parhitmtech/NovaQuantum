// --nova-free-tensors: a nova.free after each tensor's last use (Nova/Lifetimes.h), as the interpreter frees them.
// A tensor that is returned, given to a call, or carried on by a loop or an if may still be reachable, so it is left alone.
#include "Nova/Lifetimes.h"
#include "Nova/Passes.h"
#include "mlir/Pass/Pass.h"

namespace
{
    struct FreeTensors: mlir::PassWrapper<FreeTensors, mlir::OperationPass<mlir::func::FuncOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(FreeTensors)

        llvm::StringRef getArgument() const override { return "nova-free-tensors"; }
        llvm::StringRef getDescription() const override { return "Free each tensor after its last use"; }

        void runOnOperation() override 
        {
            // Collected first: inserting ops while walking would visit them too
            llvm::SmallVector<std::pair<mlir::Value, mlir::Operation*>> dead;
            getOperation().walk([&](mlir::Operation* op) {
                for (mlir::Value v : nova::allocated(op))
                {
                    if (llvm::any_of(v.getUsers(), llvm::IsaPred<nova::FreeOp>)) continue;  // freed already
                    mlir::Operation* last = nova::lastUse(v);
                    if (last && !llvm::isa<mlir::func::ReturnOp>(last)) dead.push_back({v, last});
                }
            });
            mlir::OpBuilder builder(&getContext());
            for (auto [v, last] : dead)
            {
                builder.setInsertionPointAfter(last);
                builder.create<nova::FreeOp>(last->getLoc(), v);
            }
        }
    };
}

std::unique_ptr<mlir::Pass> nova::createFreeTensorsPass() { return std::make_unique<FreeTensors>(); }