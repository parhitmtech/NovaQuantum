# The graph dialect (docs/GRAPH_IR.md): tensor programs as graphs of pure ops on values, as MLIRGraph
add_mlir_dialect_library(MLIRGraph
    GraphOps.cpp

    ADDITIONAL_HEADER_DIRS
    ${PROJECT_SOURCE_DIR}/include/Graph

    DEPENDS
    MLIRGraphOpsIncGen
    MLIRNovaOpsIncGen  # graph.import and graph.export name Nova's tensor type

    LINK_LIBS PUBLIC
    MLIRIR
    MLIRInferTypeOpInterface
    MLIRSideEffectInterfaces
    MLIRNova
)
