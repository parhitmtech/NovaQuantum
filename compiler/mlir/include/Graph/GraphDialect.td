// The graph dialect: tensor programs as graphs of pure operations on values (docs/GRAPH_IR.md)
#ifndef GRAPH_DIALECT
#define GRAPH_DIALECT

include "mlir/IR/OpBase.td"

def Graph_Dialect : Dialect {
    let name = "graph";
    let summary = "tensor programs as graphs of pure operations on values whose types carry their shapes";
    let description = [{
        A graph IR, the level of XLA's HLO or PyTorch's FX graphs. Unlike the nova dialect, where a tensor is a
        reference that nova.set can change in place, a value here is a tensor that never changes, and its type is
        MLIR's own ranked tensor type with its shape: tensor<32x64xf64>, or tensor<?x64xf64> when a size is known only
        at run time. So every op is pure: two equal ops are one (CSE), an op nothing uses goes, and a rewrite only has
        to keep the values the same. Each op works out its result's type from its operands', and a shape that cannot
        fit is an error when compiling. graph.import and graph.export are the border with Nova's references.
    }];
    let cppNamespace = "::graph";
}

// The base class of every graph op: Graph_Op<"matmul"> is the op graph.matmul
class Graph_Op<string mnemonic, list<Trait> traits = []> : Op<Graph_Dialect, mnemonic, traits>;

#endif  // GRAPH_DIALECT
