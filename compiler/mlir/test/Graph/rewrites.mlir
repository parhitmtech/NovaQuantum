// What being pure allows, and the rewrites that keep every bit (docs/GRAPH_IR.md)
// RUN: nova-opt %s --canonicalize --cse | FileCheck %s

// CHECK-LABEL: func.func @folds
// CHECK-SAME: (%[[X:.*]]: tensor<4x8xf64>)
func.func @folds(%x: tensor<4x8xf64>) -> (tensor<4x8xf64>, tensor<4x8xf64>, tensor<4x8xf64>, tensor<4x8xf64>) {
    %one = arith.constant 1.0 : f64
    %minus_zero = arith.constant -0.0 : f64
    %a = graph.transpose %x : tensor<4x8xf64>
    %b = graph.transpose %a : tensor<8x4xf64>
    %c = graph.mul_scalar %x, %one : tensor<4x8xf64>
    %d = graph.add_scalar %x, %minus_zero : tensor<4x8xf64>
    // CHECK-NEXT: %[[R:.*]] = graph.relu %[[X]]
    %e = graph.relu %x : tensor<4x8xf64>
    %f = graph.relu %e : tensor<4x8xf64>
    // CHECK-NEXT: return %[[X]], %[[X]], %[[X]], %[[R]]
    return %b, %c, %d, %f : tensor<4x8xf64>, tensor<4x8xf64>, tensor<4x8xf64>, tensor<4x8xf64>
}

// These would change bits: -0.0 + 0.0 is +0.0, and (x * a) * b rounds twice
// CHECK-LABEL: func.func @kept
func.func @kept(%x: tensor<4x8xf64>) -> (tensor<4x8xf64>, tensor<4x8xf64>) {
    %zero = arith.constant 0.0 : f64
    %a = arith.constant 0.1 : f64
    %b = arith.constant 0.3 : f64
    // CHECK: graph.add_scalar
    %c = graph.add_scalar %x, %zero : tensor<4x8xf64>
    // CHECK: graph.mul_scalar
    // CHECK: graph.mul_scalar
    %d = graph.mul_scalar %x, %a : tensor<4x8xf64>
    %e = graph.mul_scalar %d, %b : tensor<4x8xf64>
    return %c, %e : tensor<4x8xf64>, tensor<4x8xf64>
}

// Two equal products are one here, and two in the nova dialect, where each makes a tensor the program could change. What
// nothing uses goes.
// CHECK-LABEL: func.func @once
func.func @once(%x: tensor<4x4xf64>) -> tensor<4x4xf64> {
    // CHECK-NEXT: %[[P:.*]] = graph.matmul
    // CHECK-NEXT: %[[S:.*]] = graph.add %[[P]], %[[P]]
    // CHECK-NEXT: return %[[S]]
    %a = graph.matmul %x, %x : tensor<4x4xf64>, tensor<4x4xf64>
    %b = graph.matmul %x, %x : tensor<4x4xf64>, tensor<4x4xf64>
    %unused = graph.tanh %b : tensor<4x4xf64>
    %c = graph.add %a, %b : tensor<4x4xf64>, tensor<4x4xf64>
    return %c : tensor<4x4xf64>
}

// Two exports are two tensors
// CHECK-LABEL: func.func @exports
func.func @exports(%x: tensor<4x4xf64>) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    // CHECK-COUNT-2: graph.export
    %a = graph.export %x : tensor<4x4xf64> -> !nova.tensor<f64>
    %b = graph.export %x : tensor<4x4xf64> -> !nova.tensor<f64>
    return %a, %b : !nova.tensor<f64>, !nova.tensor<f64>
}
