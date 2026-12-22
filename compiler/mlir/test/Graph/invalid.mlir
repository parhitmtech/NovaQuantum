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
    // expected-error @below {{gives a matrix of sizes known at run time}}
    %c = graph.import %t : !nova.tensor<f64> -> tensor<2x?xf64>
    return
}
