// Shapes that cannot fit, and misuse at the border: errors when compiling
// RUN: nova-opt %s -split-input-file -verify-diagnostics

func.func @matmul(%a: tensor<2x3xf64>, %b: tensor<4x5xf64>) {
    // expected-error @below {{graph.matmul: a 2x3 matrix by a 4x5 one}}
    %c = graph.matmul %a, %b : tensor<2x3xf64>, tensor<4x5xf64>
    return
}

// -----

func.func @matmul_rank(%a: tensor<2x3x4xf64>, %b: tensor<4x5xf64>) {
    // expected-error @below {{graph.matmul needs matrices (rank 2)}}
    %c = graph.matmul %a, %b : tensor<2x3x4xf64>, tensor<4x5xf64>
    return
}

// -----

func.func @sizes(%a: tensor<?x3xf64>, %b: tensor<2x4xf64>) {
    // expected-error @below {{graph.add: sizes 3 and 4 differ in dimension 1}}
    %c = graph.add %a, %b : tensor<?x3xf64>, tensor<2x4xf64>
    return
}

// -----

// No broadcasting by itself: a row and a matrix are two shapes
func.func @row(%a: tensor<6x3xf64>, %b: tensor<1x3xf64>) {
    // expected-error @below {{graph.sub: sizes 6 and 1 differ in dimension 0}}
    %c = graph.sub %a, %b : tensor<6x3xf64>, tensor<1x3xf64>
    return
}

// -----

func.func @ranks(%a: tensor<6xf64>, %b: tensor<1x6xf64>) {
    // expected-error @below {{graph.mul needs operands of one rank, not 1 and 2}}
    %c = graph.mul %a, %b : tensor<6xf64>, tensor<1x6xf64>
    return
}

// -----

func.func @elements(%a: tensor<6xf64>, %b: tensor<6xf32>) {
    // expected-error @below {{graph.div needs one element type}}
    %c = graph.div %a, %b : tensor<6xf64>, tensor<6xf32>
    return
}

// -----

func.func @broadcast(%a: tensor<?x3xf64>, %b: tensor<4x3xf64>) {
    // expected-error @below {{graph.broadcast_rows needs a row, 1 x n, not ? x n}}
    %c = graph.broadcast_rows %a, %b : tensor<?x3xf64>, tensor<4x3xf64>
    return
}

// -----

func.func @result(%a: tensor<2x3xf64>, %b: tensor<3x5xf64>) {
    // expected-error @below {{failed to infer returned types}}
    // expected-error @below {{inferred type(s) 'tensor<2x5xf64>' are incompatible with return type(s) of operation 'tensor<2x6xf64>'}}
    %c = "graph.matmul"(%a, %b) : (tensor<2x3xf64>, tensor<3x5xf64>) -> tensor<2x6xf64>
    return
}

// -----

func.func @zeros(%n: index) {
    // expected-error @below {{needs 1 sizes, one for each ? in 'tensor<?x3xf64>', not 2}}
    %c = graph.zeros %n, %n : tensor<?x3xf64>
    return
}

// -----

func.func @import(%t: !nova.tensor<f64>) {
    // expected-error @below {{gives a matrix, as Nova's tensors are}}
    %c = graph.import %t : !nova.tensor<f64> -> tensor<2x?x?xf64>
    return
}

// -----

// R3's shapes, each checked when compiling
func.func @batches(%a: tensor<2x4x3xf32>, %b: tensor<3x3x8xf32>) {
    // expected-error @below {{graph.matmul: batches of 2 and 3 in dimension 0 (graph.broadcast one first)}}
    %c = graph.matmul %a, %b : tensor<2x4x3xf32>, tensor<3x3x8xf32>
    return
}

// -----

func.func @broadcast(%a: tensor<2x8xf32>) {
    // expected-error @below {{repeats dimensions of size 1 to a known size; dimension 0 is 2 to 4}}
    %b = graph.broadcast %a : tensor<2x8xf32> -> tensor<4x8xf32>
    return
}

// -----

func.func @broadcast_unknown(%a: tensor<1x8xf32>) {
    // expected-error @below {{repeats dimensions of size 1 to a known size; dimension 0 is 1 to ?}}
    %b = graph.broadcast %a : tensor<1x8xf32> -> tensor<?x8xf32>
    return
}

// -----

func.func @reshape(%a: tensor<4x8xf32>) {
    // expected-error @below {{keeps the number of elements, not 32 to 30}}
    %b = graph.reshape %a : tensor<4x8xf32> -> tensor<5x6xf32>
    return
}

// -----

func.func @permute(%a: tensor<4x2x8xf32>) {
    // expected-error @below {{graph.permute needs each dimension once, 0 to 2}}
    %b = graph.permute %a [0, 0, 1] : tensor<4x2x8xf32>
    return
}

// -----

func.func @slice(%a: tensor<4x8xf32>) {
    // expected-error @below {{graph.slice: elements 6 to 10 of 8}}
    %b = graph.slice %a along 1 from 6 to 10 : tensor<4x8xf32>
    return
}

// -----

func.func @concat(%a: tensor<2x3xf32>, %b: tensor<2x4xf32>) {
    // expected-error @below {{graph.concat: sizes 3 and 4 differ in dimension 1}}
    %c = graph.concat %a, %b along 0 : tensor<2x3xf32>, tensor<2x4xf32>
    return
}

// -----

func.func @reduce(%a: tensor<4x8xf32>) {
    // expected-error @below {{graph.reduce_sum: no axis 2 in a tensor of rank 2}}
    %b = graph.reduce_sum %a along 2 : tensor<4x8xf32>
    return
}

// -----

func.func @rms_norm(%a: tensor<4x8xf32>, %w: tensor<6xf32>) {
    // expected-error @below {{graph.rms_norm needs a weight of one dimension, as long as the tensor's last}}
    %b = graph.rms_norm %a, %w eps 1.0e-05 : tensor<4x8xf32>, tensor<6xf32>
    return
}

// -----

func.func @rope(%a: tensor<2x5x3xf32>, %c: tensor<5x3xf32>) {
    // expected-error @below {{graph.rope rotates pairs: an even last axis}}
    %b = graph.rope %a, %c, %c : tensor<2x5x3xf32>, tensor<5x3xf32>, tensor<5x3xf32>
    return
}
