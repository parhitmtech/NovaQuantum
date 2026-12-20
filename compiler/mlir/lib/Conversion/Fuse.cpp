// --nova-fuse: element-wise ops grouped into nova.fused (docs/FUSION.md), so that a chain such as sigmoid(x * k + b)
// reads its inputs once, stores only its result, and is one kernel instead of three.
//
// A group grows backward from its last op, the root, whose result is the group's only one. The op that makes an operand
// joins when
//   - it is element-wise too, so element i of it needs only element i (or a broadcast row's) of its own operands;
//   - everything that uses it is in the group, so nothing outside needs it stored;
//   - nothing between it and the root writes a tensor: it will now read its operands at the root, and must find there what
//     it would have found before.
// Only then is the group one op at the root's place, and the program the same. One thing may differ: of two errors in a
// program, another may come first, since a group's shapes are checked where the root is.
#include "Nova/NovaOps.h"
#include "Nova/Passes.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/IRMapping.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"
#include "mlir/Pass/Pass.h"
#include "llvm/ADT/SetVector.h"

using namespace mlir;

namespace
{
    constexpr size_t MaxOps = 16;  // in a group: each adds at most three inputs, and the runtime takes 64

    struct Fuse : PassWrapper<Fuse, OperationPass<func::FuncOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(Fuse)

        explicit Fuse(bool deviceMath) : deviceMath(deviceMath) {}
        bool deviceMath;

        StringRef getArgument() const override { return "nova-fuse"; }
        StringRef getDescription() const override { return "Group element-wise ops, each group to run as one kernel"; }

        void runOnOperation() override
        {
            SmallVector<Block*> blocks;
            bool counted = false;  // --nova-free-tensors has run: an op it gave a release cannot go
            getOperation().walk([&](Operation* op) {
                counted |= isa<nova::RetainOp, nova::ReleaseOp>(op);
                if (isa<nova::FusedOp>(op)) return WalkResult::skip();
                for (Region& region : op->getRegions())
                {
                    for (Block& block : region) blocks.push_back(&block);
                }
                return WalkResult::advance();
            });
            if (counted) return;
            for (Block* block : blocks)
            {
                // From the last op back, so that each group starts at the end of its chain
                SmallVector<Operation*> roots;
                for (Operation& op : llvm::reverse(*block))
                {
                    if (elementwise(&op)) roots.push_back(&op);
                }
                llvm::SmallPtrSet<Operation*, 16> gone;
                for (Operation* root : roots)
                {
                    if (gone.contains(root)) continue;
                    llvm::SetVector<Operation*> group = grow(root);
                    if (group.size() < 2) continue;
                    gone.insert(group.begin(), group.end());
                    fuse(root, group);
                }
            }
        }

        bool elementwise(Operation* op)
        {
            if (op->getNumResults() != 1) return false;
            auto type = dyn_cast<nova::TensorType>(op->getResult(0).getType());
            if (!type || !type.getElementType().isF64()) return false;
            if (isa<nova::SigmoidOp, nova::TanhOp>(op)) return deviceMath;
            return isa<nova::AddOp, nova::SubOp, nova::MulOp, nova::DivOp, nova::ScaleOp, nova::AddScalarOp, nova::ReluOp,
                       nova::ReluGradOp, nova::SigmoidGradOp, nova::TanhGradOp, nova::BroadcastRowsOp,
                       nova::MseLossGradOp>(op);
        }

        llvm::SetVector<Operation*> grow(Operation* root)
        {
            llvm::SetVector<Operation*> group;
            group.insert(root);
            for (size_t k = 0; k < group.size(); k++)  // an op that joins is looked at in turn
            {
                for (OpOperand& operand : group[k]->getOpOperands())
                {
                    Operation* from = operand.get().getDefiningOp();
                    if (!from || from->getBlock() != root->getBlock() || group.contains(from) || !elementwise(from)) continue;
                    // The loss's own gradient is one number, whatever the size of the rest
                    if (isa<nova::MseLossGradOp>(group[k]) && operand.getOperandNumber() == 0) continue;
                    bool inside = llvm::all_of(from->getUsers(), [&](Operation* u) { return group.contains(u); });
                    if (inside && group.size() < MaxOps && movable(from, root)) group.insert(from);
                }
            }
            return group;
        }

        // Whether from can run at root's place: no op between them may write a tensor's elements
        bool movable(Operation* from, Operation* root)
        {
            for (Operation* op = from->getNextNode(); op != root; op = op->getNextNode())
            {
                // These write gradients, which no element-wise op reads
                if (isa<nova::AccumulateGradOp, nova::ZeroGradOp, nova::RequiresGradOp, nova::SyncGradsOp,
                        nova::GradsAllReduceOp, nova::GradsWaitOp>(op)) continue;
                std::optional<SmallVector<MemoryEffects::EffectInstance>> effects = getEffectsRecursively(op);
                if (!effects) return false;  // an op that does not say, such as a call or a print
                for (MemoryEffects::EffectInstance& e : *effects)
                {
                    if (isa<MemoryEffects::Write>(e.getEffect()) && !isa<nova::RuntimeErrorResource>(e.getResource())) return false;
                }
            }
            return true;
        }

        void fuse(Operation* root, llvm::SetVector<Operation*>& group)
        {
            SmallVector<Operation*> ops(group.begin(), group.end());
            llvm::sort(ops, [](Operation* a, Operation* b) { return a->isBeforeInBlock(b); });
            llvm::SetVector<Value> inputs;  // what the group takes from outside, each once
            for (Operation* op : ops)
            {
                for (Value v : op->getOperands())
                {
                    if (!v.getDefiningOp() || !group.contains(v.getDefiningOp())) inputs.insert(v);
                }
            }
            OpBuilder builder(root);
            auto fused = builder.create<nova::FusedOp>(root->getLoc(), root->getResult(0).getType(), inputs.getArrayRef());
            Block* body = builder.createBlock(&fused.getBody());
            IRMapping map;
            for (Value v : inputs) map.map(v, body->addArgument(v.getType(), v.getLoc()));
            for (Operation* op : ops) builder.clone(*op, map);
            builder.create<nova::YieldOp>(root->getLoc(), map.lookup(root->getResult(0)));
            root->getResult(0).replaceAllUsesWith(fused.getResult());
            for (Operation* op : llvm::reverse(ops)) op->erase();
        }
    };
}  // namespace

std::unique_ptr<Pass> nova::createFusePass(bool deviceMath) { return std::make_unique<Fuse>(deviceMath); }
