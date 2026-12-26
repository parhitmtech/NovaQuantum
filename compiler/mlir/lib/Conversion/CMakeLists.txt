# Lowering the nova dialect toward LLVM (NovaToRuntime.cpp): the --convert-nova-to-runtime pass and the
# --nova-to-llvm pipeline
add_mlir_library(NovaConversion
    NovaToRuntime.cpp
    FreeTensors.cpp
    Autodiff.cpp
    Fuse.cpp
    Kernels.cpp
    GraphToNova.cpp
    GraphDecompose.cpp
    GraphToLinalg.cpp

    ADDITIONAL_HEADER_DIRS
    ${PROJECT_SOURCE_DIR}/include/Nova

    DEPENDS
    MLIRNovaOpsIncGen
    MLIRGraphOpsIncGen

    LINK_LIBS PUBLIC
    MLIRNova
    MLIRGraph
    MLIRQNova
    MLIRAtom
    MLIRArithDialect
    MLIRFuncDialect
    MLIRSCFDialect
    MLIRUBDialect
    MLIRLLVMDialect
    MLIRGPUDialect
    MLIRMathDialect
    MLIRLinalgDialect
    MLIRTensorDialect
    MLIRControlFlowDialect
    MLIRArithUtils
    MLIRNVVMDialect
    MLIRFuncTransforms
    MLIRSCFTransforms
    MLIRTransformUtils
    MLIRTransforms
    MLIRPass
    # MLIR's own conversions, which --nova-to-llvm runs after Nova's
    MLIRSCFToControlFlow
    MLIRArithToLLVM
    MLIRControlFlowToLLVM
    MLIRFuncToLLVM
    MLIRUBToLLVM
    MLIRMathToLibm
    # the GPU kernels fusion writes, down to PTX
    MLIRGPUToNVVMTransforms
    MLIRGPUTransforms
    MLIRNVVMTarget
    MLIRNVVMToLLVMIRTranslation
    MLIRGPUToLLVMIRTranslation
    MLIRBuiltinToLLVMIRTranslation
    MLIRLLVMToLLVMIRTranslation
    MLIRReconcileUnrealizedCasts
)
