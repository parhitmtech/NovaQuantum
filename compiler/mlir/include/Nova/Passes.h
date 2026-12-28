// Nova's passes: lowering the nova dialect toward LLVM (lib/Conversion)
#ifndef NOVA_PASSES_H
#define NOVA_PASSES_H

#include <memory>
#include <string>

#include "mlir/Pass/Pass.h"

namespace nova
{
// --convert-graph-to-nova (docs/GRAPH_IR.md): the graph dialect's ops tidied while they are pure, then lowered to nova
// ops, so the passes below see nova ops only. Nothing changes in a program without graph ops.
std::unique_ptr<mlir::Pass> createConvertGraphToNovaPass();

// --nova-capture-graphs (docs/GRAPH_IR.md, R2): nova ops whose shapes the analysis proves fit, as graph ops, for
// --convert-graph-to-nova to tidy and lower back. It runs after autodiff, with nova-compile --graph.
std::unique_ptr<mlir::Pass> createCaptureGraphsPass();

// --graph-decompose (R3): softmax, rms_norm, silu and rope written in the graph's primitives
std::unique_ptr<mlir::Pass> createGraphDecomposePass();

// --convert-graph-to-linalg (R3): the graph's primitives as linalg, tensor and math ops, for MLIR's own lowering to LLVM
std::unique_ptr<mlir::Pass> createConvertGraphToLinalgPass();

// --graph-fuse (R4): element-wise linalg loops merged into their readers, where nothing is computed twice
std::unique_ptr<mlir::Pass> createGraphFusePass();

// --graph-tile (R4): linalg loops cut into tiles that fit the cache, each chain fused into its last loop's tiles
// (tile x tile, 32 if not given)
std::unique_ptr<mlir::Pass> createGraphTilePass(int64_t tile = 32);

// --nova-graph-loops (R4): each captured graph whose sizes are numbers as a function of its own, called with its tensors,
// whose graph ops buildGraphLoopsPipeline compiles to loops that read and write their elements in place. Graphs that
// cannot be are left for --convert-graph-to-nova. Without deviceMath (a GPU without CUDA's library of exp and the like),
// graphs that need those are left too.
std::unique_ptr<mlir::Pass> createGraphLoopsPass(bool deviceMath = true);

// --nova-graph-buffers: MLIR's deallocation, on those functions only
std::unique_ptr<mlir::Pass> createGraphBuffersPass();

// --nova-graph-gpu: in those functions, the parallel loops mapped to a GPU's blocks and threads, and their buffers the GPU's
std::unique_ptr<mlir::Pass> createGraphGpuPass();

// What makes those functions loops: the graph ops tidied, written in primitives, as linalg, fused and cut into tiles of
// tile (0: not cut), then given buffers, the exports' the tensors' own, and lowered to loops over memrefs; with gpu, to
// GPU kernels instead, not cut into tiles of the cache (the GPU's blocks take their place)
void buildGraphLoopsPipeline(mlir::OpPassManager& pm, int64_t tile, bool gpu = false);

// Whether anything in op (the op itself, or one in its regions) can change a tensor: a write to one, a write that does not
// say to what, or a call
bool mayWriteTensors(mlir::Operation* op);

// --convert-nova-to-runtime: nova ops become calls to Nova's C runtime (runtime/nova_runtime.c), and @main returns
// an i32, as C's main does
std::unique_ptr<mlir::Pass> createConvertNovaToRuntimePass();

// --nova-autodiff: each nova.backward written out as the backward pass, in nova ops (Autodiff.cpp). It runs first in
// both pipelines below, since everything after it must see the backward pass.
std::unique_ptr<mlir::Pass> createAutodiffPass();

// --nova-free-tensors: reference counting (nova.retain, nova.release), so each tensor is freed after its last use
std::unique_ptr<mlir::Pass> createFreeTensorsPass();

// --nova-fuse: element-wise ops grouped into nova.fused (docs/FUSION.md), before --nova-free-tensors. deviceMath: whether
// the kernels can call exp and tanh, which a GPU's get from a library of CUDA's
std::unique_ptr<mlir::Pass> createFusePass(bool deviceMath = true);

// --nova-outline-kernels, after --nova-free-tensors: each nova.fused as a kernel of its own and calls that launch it. The
// kernel is written as a loop for the CPU and, given a GPU (sm_80), as a gpu.func too, in a module nova_kernels
std::unique_ptr<mlir::Pass> createOutlineKernelsPass(std::string arch = "");

// --nova-embed-kernels: the PTX of nova_kernels (a gpu.binary by then) as a string the program carries
std::unique_ptr<mlir::Pass> createEmbedKernelsPass();

// Whether the two pipelines below capture graphs and fuse, and for what
struct FuseOptions
{
    bool fuse = false;
    std::string arch;        // the GPU, as sm_80; none writes kernels for the CPU only
    std::string toolkit;     // where CUDA is, for its library of device functions (exp, tanh)
    bool deviceMath = true;  // false: that library was not found, so ops that need it are not fused
    bool graph = false;      // --graph: tensor code captured as graphs and tidied, after autodiff (R2)
    bool graphLoops = false; // with graph: those graphs compiled to loops (R4), not run on the runtime
    int64_t graphTile = 32;  // and the size of their tiles (0: not cut)
    bool graphGpu = false;   // and on the GPU (arch), as kernels
};

// Registers the three passes above, and the dialects of the kernels with what turns them into PTX
void registerFusionPasses();
void registerKernelTargets(mlir::DialectRegistry& registry);

// The --nova-to-llvm pipeline: --nova-autodiff, canonicalize and CSE, fusion if asked for, --nova-free-tensors,
// --convert-nova-to-runtime, then MLIR's conversions of scf, arith, cf, func and ub to the llvm dialect. pm runs on the
// module.
void buildNovaToLLVMPipeline(mlir::OpPassManager& pm, const FuseOptions& fuse = {});

// Registers the passes above and the --nova-to-llvm pipeline with nova-opt's command line
void registerPasses();

// Prints, for each function, the tensors it allocates, their sizes and its peak memory, to stderr (docs/MEMORY_BUDGETS.md,
// M1). It reads the reference counting, so it runs after --nova-free-tensors.
std::unique_ptr<mlir::Pass> createMemoryReportPass();

// An error if the program can need more than budget bytes of tensors, and a warning if that cannot be told. It also runs
// after --nova-free-tensors.
std::unique_ptr<mlir::Pass> createMemoryBudgetPass(int64_t budget);

// The same for each function with a budget of its own (@memory(80 GiB) in Nova, the nova.memory attribute here), at each
// call of it from main with that call's sizes, or on its own if main never calls it
std::unique_ptr<mlir::Pass> createFunctionBudgetsPass();

// Makes the program fit budget bytes of tensors where it can, by making tensors again instead of holding them (M2 part
// 8), with a remark at each. It runs after --nova-free-tensors too, and unlike the three above it changes the program.
std::unique_ptr<mlir::Pass> createRecomputePass(int64_t budget);

// Makes the program fit budget bytes of tensors where it can, by running training steps on a few of their rows at a
// time (M2 part 9), with a remark at each. Unlike the four above, it runs before --nova-autodiff: it splits each
// nova.backward, and the passes the others need run on copies of its own.
std::unique_ptr<mlir::Pass> createMicroBatchPass(int64_t budget);

// Data parallelism (docs/DISTRIBUTED.md, P2): each training step's rows split across ranks, before --nova-autodiff,
// with a nova.sync_grads after each backward and only rank 0 printing; main gets nova.ranks, which nova-compile reads
std::unique_ptr<mlir::Pass> createDataParallelPass(int64_t ranks);

// After --nova-autodiff: each nova.sync_grads as buckets of about bytes, each started where its gradients are final
std::unique_ptr<mlir::Pass> createGradBucketsPass(int64_t bytes);

// ZeRO (docs/DISTRIBUTED.md, P3), after --nova-data-parallel: the stage (0 to 2) at which each rank's tensors fit
// budget bytes, or the stage given (stage >= 0), as main's nova.zero
std::unique_ptr<mlir::Pass> createZeroPass(int64_t budget, int64_t stage);

// Tensor parallelism (docs/DISTRIBUTED.md, P4), before --nova-autodiff: the tensors shard() names split over the 
// ranks, every value's layout worked out, and the collectives its uses need put in; main gets nova.ranks
std::unique_ptr<mlir::Pass> createTensorParallelPass(int64_t ranks); 

// ZeRO's stage 3, after --nova-autodiff: each weight sharded after its mark, and gathered whole before each use
std::unique_ptr<mlir::Pass> createShardWeightsPass();

// Adds the passes the first four above need before them
void prepareForMemoryPasses(mlir::OpPassManager& pm, const FuseOptions& fuse = {});

// Registers Nova's analyses (lib/Analysis) with nova-opt's command line
void registerAnalysisPasses();
}  // namespace nova

#endif  // NOVA_PASSES_H
