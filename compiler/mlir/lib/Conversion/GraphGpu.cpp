// --nova-graph-gpu (docs/GRAPH_IR.md, R4): the loops of the functions --nova-graph-loops wrote, made GPU kernels, for
// --graph --gpu, where a tensor's elements are on the GPU.
//
// It runs after --convert-linalg-to-parallel-loops, on those functions only. Each nest of parallel loops is cut into
// blocks of 8 x 32 elements (of its last two dimensions; 1 of each before them): the blocks are the GPU's blocks, the last
// dimension block x, then y, then z, and the elements of a block its threads, the last dimension thread x, so that
// neighbouring threads read neighbouring numbers. A block at an edge has threads past the end, which do nothing. Then
// --convert-parallel-loops-to-gpu makes each nest a gpu.launch.
//
// A sum stays a loop in its thread, from the first k up, as the CPU's loops add, and each multiply and add is rounded on
// its own (PTX's mul.rn and add.rn, which ptxas does not fuse): the numbers are the CPU's to the bit, except those of
// functions such as exp, which are CUDA's on a GPU.
//
// The buffers between kernels are the GPU's (gpu.alloc and gpu.dealloc, for memref.alloc and memref.dealloc), and so are
// copies between them (gpu.memcpy).
#include "Nova/Passes.h"
#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/GPU/IR/GPUDialect.h"
#include "mlir/Dialect/GPU/Transforms/ParallelLoopMapper.h"
#include "mlir/Dialect/MemRef/IR/MemRef.h"
#include "mlir/Dialect/SCF/IR/SCF.h"
#include "mlir/Dialect/SCF/Transforms/Transforms.h"
#include "mlir/Pass/Pass.h"

using namespace mlir;

namespace
{
    constexpr int64_t Columns = 32;  // threads along the last dimension: a warp, reading 32 neighbouring numbers
    constexpr int64_t Rows = 8;      // and along the one before: 256 threads a block

    struct GraphGpu : PassWrapper<GraphGpu, OperationPass<func::FuncOp>>
    {
        MLIR_DEFINE_EXPLICIT_INTERNAL_INLINE_TYPE_ID(GraphGpu)

        StringRef getArgument() const override { return "nova-graph-gpu"; }
        StringRef getDescription() const override
        {
            return "In the functions --nova-graph-loops wrote, each nest of parallel loops mapped to a GPU's blocks and "
                   "threads, and the buffers between them the GPU's";
        }
        void getDependentDialects(DialectRegistry& registry) const override
        {
            registry.insert<gpu::GPUDialect, scf::SCFDialect, memref::MemRefDialect>();
        }

        void runOnOperation() override
        {
            func::FuncOp f = getOperation();
            if (!f->hasAttr("nova.graph_loops")) return;
            SmallVector<scf::ParallelOp> nests;
            f.walk([&](scf::ParallelOp loop) {
                if (!loop->getParentOfType<scf::ParallelOp>()) nests.push_back(loop);
            });
            for (scf::ParallelOp loop : nests)
            {
                if (failed(map(loop))) return signalPassFailure();
            }
            onTheGpu(f);
        }

        // The nest cut into blocks and mapped: block x and thread x along the last dimension
        LogicalResult map(scf::ParallelOp loop)
        {
            int64_t n = loop.getNumLoops();
            SmallVector<int64_t> sizes(n, 1);
            sizes[n - 1] = Columns;
            if (n >= 2) sizes[n - 2] = Rows;
            auto [blocks, threads] = scf::tileParallelLoop(loop, sizes, /*noMinMaxBounds=*/true);
            MLIRContext* context = loop.getContext();
            AffineMap same = AffineMap::getMultiDimIdentityMap(1, context);
            auto mapping = [&](int64_t loops, ArrayRef<gpu::Processor> from) {
                SmallVector<gpu::ParallelLoopDimMappingAttr> dims;
                for (int64_t d = 0; d < loops; d++)
                {
                    size_t fromEnd = size_t(loops - 1 - d);  // the last dimension first
                    gpu::Processor p = fromEnd < from.size() ? from[fromEnd] : gpu::Processor::Sequential;
                    dims.push_back(gpu::ParallelLoopDimMappingAttr::get(context, p, same, same));
                }
                return dims;
            };
            if (failed(gpu::setMappingAttr(blocks, mapping(n, {gpu::Processor::BlockX, gpu::Processor::BlockY,
                                                               gpu::Processor::BlockZ}))))
                return blocks.emitError("cannot be mapped to the GPU's blocks");
            if (failed(gpu::setMappingAttr(threads, mapping(n, {gpu::Processor::ThreadX, gpu::Processor::ThreadY}))))
                return threads.emitError("cannot be mapped to the GPU's threads");
            return success();
        }

        // The buffers made between the loops, and the copies between them, on the GPU
        void onTheGpu(func::FuncOp f)
        {
            SmallVector<Operation*> ops;
            f.walk([&](Operation* op) {
                if (llvm::isa<memref::AllocOp, memref::DeallocOp, memref::CopyOp>(op)) ops.push_back(op);
            });
            for (Operation* op : ops)
            {
                OpBuilder b(op);
                Location loc = op->getLoc();
                if (auto alloc = llvm::dyn_cast<memref::AllocOp>(op))
                {
                    auto made = b.create<gpu::AllocOp>(loc, alloc.getType(), /*asyncToken=*/Type(), ValueRange{},
                                                       alloc.getDynamicSizes(), alloc.getSymbolOperands(),
                                                       /*hostShared=*/false);
                    alloc.replaceAllUsesWith(made.getMemref());
                }
                else if (auto dealloc = llvm::dyn_cast<memref::DeallocOp>(op))
                {
                    b.create<gpu::DeallocOp>(loc, /*asyncToken=*/Type(), ValueRange{}, dealloc.getMemref());
                }
                else
                {
                    auto copy = llvm::cast<memref::CopyOp>(op);
                    b.create<gpu::MemcpyOp>(loc, /*asyncToken=*/Type(), ValueRange{}, copy.getTarget(), copy.getSource());
                }
                op->erase();
            }
        }
    };
}  // namespace

std::unique_ptr<Pass> nova::createGraphGpuPass() { return std::make_unique<GraphGpu>(); }
