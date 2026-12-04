// Nova's passes: lowering the nova dialect toward LLVM (lib/Conversion)
#ifndef NOVA_PASSES_H
#define NOVA_PASSES_H

#include <memory>

#include "mlir/Pass/Pass.h"

namespace nova
{
// --convert-nova-to-runtime: nova ops become calls to Nova's C runtime (runtime/nova_runtime.c), and @main returns
// an i32, as C's main does
std::unique_ptr<mlir::Pass> createConvertNovaToRuntimePass();

// --nova-free-tensors: reference counting (nova.retain, nova.release), so each tensor is freed after its last use
std::unique_ptr<mlir::Pass> createFreeTensorsPass();

// The --nova-to-llvm pipeline: canonicalize and CSE, --nova-free-tensors, --convert-nova-to-runtime, then MLIR's
// conversions of scf, arith, cf, func and ub to the llvm dialect. pm runs on the module.
void buildNovaToLLVMPipeline(mlir::OpPassManager& pm);

// Registers the passes above and the --nova-to-llvm pipeline with nova-opt's command line
void registerPasses();

// --nova-memory-report: for each function, the tensors it allocates (and, as M1 grows, their sizes, lifetimes and
// the function's peak memory), to stderr (docs/MEMORY_BUDGETS.md, M1)
std::unique_ptr<mlir::Pass> createMemoryReportPass();

// Registers Nova;s analyses (lib/Analysis) with nova-opt's command line
void registerAnalysisPasses();
}  // namespace nova

#endif  // NOVA_PASSES_H
