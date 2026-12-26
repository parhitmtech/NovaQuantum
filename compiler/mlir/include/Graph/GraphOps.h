// The graph dialect's ops (graph::MatmulOp, ...), as TableGen writes them from GraphOps.td
#ifndef GRAPH_GRAPHOPS_H
#define GRAPH_GRAPHOPS_H

#include "mlir/Bytecode/BytecodeOpInterface.h"  // ops with attributes (R3) read and write them as bytecode
#include "mlir/IR/BuiltinTypes.h"
#include "mlir/IR/OpDefinition.h"
#include "mlir/Interfaces/InferTypeOpInterface.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"

#include "Graph/GraphDialect.h"

#define GET_OP_CLASSES
#include "Graph/GraphOps.h.inc"

#endif  // GRAPH_GRAPHOPS_H
