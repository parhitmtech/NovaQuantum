// The graph dialect's ops (docs/GRAPH_IR.md)
#ifndef GRAPH_OPS
#define GRAPH_OPS

include "Graph/GraphDialect.td"
include "mlir/IR/BuiltinTypes.td"
include "mlir/Interfaces/InferTypeOpInterface.td"
include "mlir/Interfaces/SideEffectInterfaces.td"

// A value of the graph: MLIR's ranked tensor, of f32 or f64. Its shape is in its type, ? for a size known at run time.
def Graph_Tensor : RankedTensorOf<[F32, F64]>;

// ─────────────────────────────────────────────────────────────────────────────
// The border with Nova's references
// ─────────────────────────────────────────────────────────────────────────────

// %v = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
// The value a Nova tensor holds here. Not pure: it reads the tensor, so it stays after the writes before it. A matrix;
// a size in its type is a promise nothing checks at run time, as tensor.cast's is, so only --nova-capture-graphs, which
// proves the shapes, writes one. Written by hand, the sizes are ?.
def Graph_ImportOp : Graph_Op<"import", [MemoryEffects<[MemRead]>]> {
    let summary = "the value a Nova tensor holds";
    let arguments = (ins AnyType:$tensor);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor attr-dict `:` type($tensor) `->` type($result)";
    let hasVerifier = 1;
}

// %t = graph.export %v : tensor<4x8xf64> -> !nova.tensor<f64>
// A new Nova tensor holding a value. Not pure either: each export is a tensor of its own, which the program may change,
// so two of them are never merged.
def Graph_ExportOp : Graph_Op<"export"> {
    let summary = "a new Nova tensor holding a value";
    let arguments = (ins Graph_Tensor:$value);
    let results = (outs Res<AnyType, "a new Nova tensor", [MemAlloc]>:$result);
    let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
    let hasVerifier = 1;
}

// ─────────────────────────────────────────────────────────────────────────────
// Values
// ─────────────────────────────────────────────────────────────────────────────

// %z = graph.zeros %rows : tensor<?x8xf64>   one index for each ? in the type, in order
class Graph_FillOp<string mnemonic, string what> : Graph_Op<mnemonic, [Pure]> {
    let summary = "a tensor of " # what;
    let arguments = (ins Variadic<Index>:$sizes);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$sizes attr-dict `:` type($result)";
    let hasVerifier = 1;
}

def Graph_ZerosOp : Graph_FillOp<"zeros", "zeros">;
def Graph_OnesOp : Graph_FillOp<"ones", "ones">;

// ─────────────────────────────────────────────────────────────────────────────
// Element by element
// ─────────────────────────────────────────────────────────────────────────────

// %c = graph.add %a, %b : tensor<4x?xf64>, tensor<?x8xf64>     (the result: tensor<4x8xf64>)
// Two tensors of one shape, combined element by element. No broadcasting: a row combined with every row of a matrix is
// graph.broadcast_rows first, as in XLA, so every op's shape rule is one line. The operands' types may differ only where
// one size is ?, and the result takes what is known of each (InferTypeOpAdaptor: GraphOps.cpp works the type out, the
// parser needs only the operands', and the verifier checks the result's).
class Graph_BinaryOp<string mnemonic, string what> : Graph_Op<mnemonic, [Pure, InferTypeOpAdaptor]> {
    let summary = "element-wise " # what # " of two tensors";
    let arguments = (ins Graph_Tensor:$lhs, Graph_Tensor:$rhs);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($lhs) `,` type($rhs)";
}

def Graph_AddOp : Graph_BinaryOp<"add", "sum">;
def Graph_SubOp : Graph_BinaryOp<"sub", "difference">;
def Graph_MulOp : Graph_BinaryOp<"mul", "product">;
def Graph_DivOp : Graph_BinaryOp<"div", "quotient">;

// %y = graph.relu %x : tensor<4x8xf64>   (sigmoid, tanh): the same type in and out
class Graph_UnaryOp<string mnemonic, string what> : Graph_Op<mnemonic, [Pure, SameOperandsAndResultType]> {
    let summary = what # " of each element";
    let arguments = (ins Graph_Tensor:$tensor);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor attr-dict `:` type($tensor)";
}

def Graph_ReluOp : Graph_UnaryOp<"relu", "max(0, x)"> { let hasFolder = 1; }
def Graph_SigmoidOp : Graph_UnaryOp<"sigmoid", "1 / (1 + e^-x)">;
def Graph_TanhOp : Graph_UnaryOp<"tanh", "tanh(x)">;

// %y = graph.mul_scalar %x, %k : tensor<4x8xf64>   every element times a number (add_scalar: plus one), of the
// tensor's element type
defvar ElementType = "::llvm::cast<::mlir::RankedTensorType>($_self).getElementType()";
class Graph_ScalarOp<string mnemonic, string what>
    : Graph_Op<mnemonic, [Pure, AllTypesMatch<["tensor", "result"]>,
                          TypesMatchWith<"the number is the tensor's element type", "tensor", "scalar", ElementType>]> {
    let summary = what;
    let arguments = (ins Graph_Tensor:$tensor, AnyFloat:$scalar);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor `,` $scalar attr-dict `:` type($tensor)";
    let hasFolder = 1;
}

def Graph_MulScalarOp : Graph_ScalarOp<"mul_scalar", "every element times a number">;
def Graph_AddScalarOp : Graph_ScalarOp<"add_scalar", "every element plus a number">;

// %b = graph.broadcast_rows %row, %like : tensor<1x8xf64>, tensor<?x8xf64>   (the result: tensor<?x8xf64>)
// The row in every row of a tensor of like's shape; like gives only its shape. Nova's x + row is
// graph.add %x, (graph.broadcast_rows %row, %x).
def Graph_BroadcastRowsOp : Graph_Op<"broadcast_rows", [Pure, InferTypeOpAdaptor]> {
    let summary = "a row repeated to another tensor's shape";
    let arguments = (ins Graph_Tensor:$row, Graph_Tensor:$like);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$row `,` $like attr-dict `:` type($row) `,` type($like)";
}

// ─────────────────────────────────────────────────────────────────────────────
// Matrices
// ─────────────────────────────────────────────────────────────────────────────

// %c = graph.matmul %a, %b : tensor<4x3xf64>, tensor<3x8xf64>   (the result: tensor<4x8xf64>; 4x3 by 5x8 is an error)
def Graph_MatmulOp : Graph_Op<"matmul", [Pure, InferTypeOpAdaptor]> {
    let summary = "matrix product";
    let arguments = (ins Graph_Tensor:$lhs, Graph_Tensor:$rhs);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($lhs) `,` type($rhs)";
}

// %t = graph.transpose %a : tensor<4x8xf64>   (the result: tensor<8x4xf64>)
def Graph_TransposeOp : Graph_Op<"transpose", [Pure, InferTypeOpAdaptor]> {
    let summary = "a matrix's transpose";
    let arguments = (ins Graph_Tensor:$tensor);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor attr-dict `:` type($tensor)";
    let hasFolder = 1;
}

// %s = graph.sum_rows %a : tensor<4x8xf64>   (the result: tensor<1x8xf64>, the columns' sums)
def Graph_SumRowsOp : Graph_Op<"sum_rows", [Pure, InferTypeOpAdaptor]> {
    let summary = "the sum of a matrix's rows";
    let arguments = (ins Graph_Tensor:$tensor);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor attr-dict `:` type($tensor)";
}

// %l = graph.mse_loss %pred, %target : tensor<4x8xf64>, tensor<4x8xf64>   (the result: tensor<1x1xf64>)
def Graph_MseLossOp : Graph_Op<"mse_loss", [Pure, InferTypeOpAdaptor]> {
    let summary = "the mean squared error";
    let arguments = (ins Graph_Tensor:$pred, Graph_Tensor:$target);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$pred `,` $target attr-dict `:` type($pred) `,` type($target)";
}

#endif  // GRAPH_OPS
