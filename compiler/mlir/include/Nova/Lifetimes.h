// Tensor lifetimes: which values an op allocates, and where each one's last use is. Shared by --nova-free-tensors,
// which frees a tensor there, and --nova-memory-report, which predicts the peak that gives.
#ifndef NOVA_LIFETIMES_H
#define NOVA_LIFETIMES_H

#include "Nova/NovaOps.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"

namespace nova 
{
    // The values op allocates: its own results that it declares a MemAlloc effect on
    inline llvm::SmallVector<mlir::Value> allocated(mlir::Operation* op)
    {
        llvm::SmallVector<mlir::Value> out;
        auto effects = llvm::dyn_cast<mlir::MemoryEffectOpInterface>(op);
        if (!effects) return out;
        llvm::SmallVector<mlir::MemoryEffects::EffectInstance> list;
        effects.getEffects(list);
        for (mlir::MemoryEffects::EffectInstance& e : list)
        {
            if (!llvm::isa<mlir::MemoryEffects::Allocate>(e.getEffect())) continue;
            if (mlir::Value v = e.getValue(); v && v.getDefiningOp() == op) out.push_back(v);
        }
        return out;
    }

    // The op after which nothing uses v, in the block v is made in (an op with regions holds the uses inside it). Null if 
    // v is handed to an op that could keep it: a call, or a loop or an if that carries it on.
    inline mlir::Operation* lastUse(mlir::Value v)
    {
        mlir::Operation* last = v.getDefiningOp();
        for (mlir::Operation* user : v.getUsers())
        {
            if (!llvm::isa_and_nonnull<NovaDialect>(user->getDialect()) && !llvm::isa<mlir::func::ReturnOp>(user))
            {
                return nullptr;
            }
            mlir::Operation* in = last->getBlock()->findAncestorOpInBlock(*user);
            if (!in) return nullptr;  // used in another block
            if (last->isBeforeInBlock(in)) last = in;
        }
        return last;
    }
}

#endif  // NOVA_LIFETIMES_H