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
// Batched when the operands have more dimensions, the same ones before the last two: tensor<2x4x3xf32> by
// tensor<2x3x8xf32> is tensor<2x4x8xf32>, two products. No broadcasting of the batch: graph.broadcast first.
def Graph_MatmulOp : Graph_Op<"matmul", [Pure, InferTypeOpAdaptor]> {
    let summary = "matrix product, batched over the dimensions before the last two";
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

// ─────────────────────────────────────────────────────────────────────────────
// Language models (R3): what a Llama decoder is written in. These run through --convert-graph-to-linalg (MLIR's
// linalg, tensor and math dialects, then LLVM), not on Nova's runtime, so f32 runs too. The first group are the
// primitives that pass lowers; the second, softmax, rms_norm, silu and rope, are written in them by --graph-decompose.
// ─────────────────────────────────────────────────────────────────────────────

// An integer tensor: the ids graph.gather looks up
def Graph_Ids : RankedTensorOf<[I32, I64]>;

def Graph_ExpOp : Graph_UnaryOp<"exp", "e^x">;
def Graph_RsqrtOp : Graph_UnaryOp<"rsqrt", "1 / sqrt(x)">;
def Graph_NegOp : Graph_UnaryOp<"neg", "-x">;

// %s = graph.reduce_sum %x along 1 : tensor<4x8xf32>   (the result: tensor<4x1xf32>)
// The sum, or the largest, along one axis, which stays with size 1 (PyTorch's keepdim=True), so the result broadcasts
// back against the tensor
class Graph_ReduceOp<string mnemonic, string what> : Graph_Op<mnemonic, [Pure, InferTypeOpAdaptor]> {
    let summary = what # " along an axis";
    let arguments = (ins Graph_Tensor:$tensor, I64Attr:$axis);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor `along` $axis attr-dict `:` type($tensor)";
}

def Graph_ReduceSumOp : Graph_ReduceOp<"reduce_sum", "the sum">;
def Graph_ReduceMaxOp : Graph_ReduceOp<"reduce_max", "the largest element">;

// %b = graph.broadcast %x : tensor<1x8xf32> -> tensor<4x8xf32>
// The tensor repeated along each dimension of size 1 to the result's size. The rank stays: graph.reshape adds
// dimensions. Explicit, as in XLA, so no other op broadcasts.
def Graph_BroadcastOp : Graph_Op<"broadcast", [Pure]> {
    let summary = "a tensor repeated along its dimensions of size 1";
    let arguments = (ins Graph_Tensor:$tensor);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor attr-dict `:` type($tensor) `->` type($result)";
    let hasVerifier = 1;
    let hasFolder = 1;
}

// %r = graph.reshape %x : tensor<4x8xf32> -> tensor<4x2x4xf32>
// The same elements, in the same order, in another shape. Both shapes known (R3).
def Graph_ReshapeOp : Graph_Op<"reshape", [Pure]> {
    let summary = "the same elements in another shape";
    let arguments = (ins Graph_Tensor:$tensor);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor attr-dict `:` type($tensor) `->` type($result)";
    let hasVerifier = 1;
    let hasFolder = 1;
}

// %p = graph.permute %x [1, 0, 2] : tensor<4x2x8xf32>   (the result: tensor<2x4x8xf32>; dimension i of the result is
// dimension perm[i] of the tensor)
def Graph_PermuteOp : Graph_Op<"permute", [Pure, InferTypeOpAdaptor]> {
    let summary = "a tensor's dimensions in another order";
    let arguments = (ins Graph_Tensor:$tensor, DenseI64ArrayAttr:$perm);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor $perm attr-dict `:` type($tensor)";
    let hasFolder = 1;
}

// %s = graph.slice %x along 1 from 0 to 4 : tensor<2x8xf32>   (the result: tensor<2x4xf32>, elements 0 to 3)
def Graph_SliceOp : Graph_Op<"slice", [Pure, InferTypeOpAdaptor]> {
    let summary = "the elements from start to end - 1 along an axis";
    let arguments = (ins Graph_Tensor:$tensor, I64Attr:$axis, I64Attr:$start, I64Attr:$end);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor `along` $axis `from` $start `to` $end attr-dict `:` type($tensor)";
}

// %c = graph.concat %a, %b along 1 : tensor<2x4xf32>, tensor<2x4xf32>   (the result: tensor<2x8xf32>)
def Graph_ConcatOp : Graph_Op<"concat", [Pure, InferTypeOpAdaptor]> {
    let summary = "tensors joined along an axis";
    let arguments = (ins Variadic<Graph_Tensor>:$tensors, I64Attr:$axis);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensors `along` $axis attr-dict `:` type($tensors)";
}

// %e = graph.gather %table[%ids] : tensor<32x16xf32>, tensor<5xi64>   (the result: tensor<5x16xf32>)
// The rows of table that ids name: an embedding lookup. An id outside the table stops the program.
def Graph_GatherOp : Graph_Op<"gather", [Pure, InferTypeOpAdaptor]> {
    let summary = "the rows of a table that ids name";
    let arguments = (ins Graph_Tensor:$table, Graph_Ids:$ids);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$table `[` $ids `]` attr-dict `:` type($table) `,` type($ids)";
}

// %y = graph.convert %x : tensor<4x8xf64> -> tensor<4x8xf32>   each element rounded to the other float type
def Graph_ConvertOp : Graph_Op<"convert", [Pure]> {
    let summary = "a tensor in another float type";
    let arguments = (ins Graph_Tensor:$tensor);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor attr-dict `:` type($tensor) `->` type($result)";
    let hasVerifier = 1;
}

// The ops models are written in, each the primitives above by --graph-decompose (GraphDecompose.cpp says how)

// %y = graph.silu %x : tensor<4x8xf32>   x * sigmoid(x), the activation of Llama's MLP
def Graph_SiluOp : Graph_UnaryOp<"silu", "x * sigmoid(x)">;

// %p = graph.softmax %x along 2 : tensor<2x4x4xf32>   e^x / the sum of e^x along the axis, with the largest
// subtracted first so e^x cannot overflow
def Graph_SoftmaxOp : Graph_Op<"softmax", [Pure, SameOperandsAndResultType]> {
    let summary = "softmax along an axis";
    let arguments = (ins Graph_Tensor:$tensor, I64Attr:$axis);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor `along` $axis attr-dict `:` type($tensor)";
    let hasVerifier = 1;
}

// %n = graph.rms_norm %x, %w eps 1.0e-05 : tensor<5x16xf32>, tensor<16xf32>
// Llama's RMSNorm over the last axis: x / sqrt(mean(x^2) + eps) * w, w one number for each element of that axis
def Graph_RmsNormOp : Graph_Op<"rms_norm", [Pure, InferTypeOpAdaptor]> {
    let summary = "root-mean-square normalization over the last axis";
    let arguments = (ins Graph_Tensor:$tensor, Graph_Tensor:$weight, F64Attr:$eps);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor `,` $weight `eps` $eps attr-dict `:` type($tensor) `,` type($weight)";
}

// %r = graph.rope %q, %cos, %sin : tensor<4x5x4xf32>, tensor<5x4xf32>, tensor<5x4xf32>
// Rotary position embedding as Llama applies it: x * cos + rotate_half(x) * sin, where rotate_half(x) is the
// second half of the last axis negated, then the first half. cos and sin hold a row for each position (the axis
// before the last) and are the same for every dimension before that.
def Graph_RopeOp : Graph_Op<"rope", [Pure, InferTypeOpAdaptor]> {
    let summary = "rotary position embedding";
    let arguments = (ins Graph_Tensor:$tensor, Graph_Tensor:$cos, Graph_Tensor:$sin);
    let results = (outs Graph_Tensor:$result);
    let assemblyFormat = "$tensor `,` $cos `,` $sin attr-dict `:` type($tensor) `,` type($cos) `,` type($sin)";
}

#endif  // GRAPH_OPS
