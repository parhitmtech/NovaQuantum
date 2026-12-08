// RUN: nova-opt %s --nova-autodiff | FileCheck %s
//
// --nova-autodiff writes each nova.backward out as the backward pass: from the loss's gradient (ones), each active op's
// derivative in reverse order, added to the marked tensors' gradients. A tensor that is not marked is a constant.

// CHECK-LABEL: func.func @product
// CHECK: %[[Y:.*]] = nova.mul %arg0, %arg1
// CHECK-NEXT: %[[G:.*]] = nova.ones_like %[[Y]]
// CHECK-NEXT: %[[D:.*]] = nova.mul %[[G]], %arg1
// CHECK-NEXT: nova.accumulate_grad %arg0, %[[D]]
// CHECK-NEXT: return
func.func @product(%w: !nova.tensor<f64>, %x: !nova.tensor<f64>) {
    nova.requires_grad %w : !nova.tensor<f64>
    %y = nova.mul %w, %x : !nova.tensor<f64>
    nova.backward %y : !nova.tensor<f64>
    return
}

// An intermediate used twice gets the sum of both gradients before its own derivative
// CHECK-LABEL: func.func @square
// CHECK: %[[A:.*]] = nova.scale %arg0, %arg1
// CHECK: %[[G:.*]] = nova.ones_like
// CHECK-NEXT: %[[L:.*]] = nova.mul %[[G]], %[[A]]
// CHECK-NEXT: %[[R:.*]] = nova.mul %[[G]], %[[A]]
// CHECK-NEXT: %[[S:.*]] = nova.add %[[L]], %[[R]]
// CHECK-NEXT: %[[D:.*]] = nova.scale %[[S]], %arg1
// CHECK-NEXT: nova.accumulate_grad %arg0, %[[D]]
func.func @square(%w: !nova.tensor<f64>, %k: f64) {
    nova.requires_grad %w : !nova.tensor<f64>
    %a = nova.scale %w, %k : !nova.tensor<f64>
    %y = nova.mul %a, %a : !nova.tensor<f64>
    nova.backward %y : !nova.tensor<f64>
    return
}

// A bias row: its gradient is the loss's summed to its shape
// CHECK-LABEL: func.func @bias
// CHECK: %[[G:.*]] = nova.ones_like
// CHECK-NEXT: %[[D:.*]] = nova.sum_to %[[G]], %arg1
// CHECK-NEXT: nova.accumulate_grad %arg1, %[[D]]
func.func @bias(%x: !nova.tensor<f64>, %b: !nova.tensor<f64>) {
    nova.requires_grad %b : !nova.tensor<f64>
    %y = nova.add %x, %b : !nova.tensor<f64>
    nova.backward %y : !nova.tensor<f64>
    return
}

// Through @ and .T: a matmul's operands get matmul_grad_lhs and _rhs of its gradient, a transpose's the gradient
// transposed. x is not marked, so it gets none.
// CHECK-LABEL: func.func @layer
// CHECK: %[[T:.*]] = nova.transpose %arg0
// CHECK-NEXT: %[[Y:.*]] = nova.matmul %arg1, %[[T]]
// CHECK-NEXT: %[[G:.*]] = nova.ones_like %[[Y]]
// CHECK-NEXT: %[[GT:.*]] = nova.matmul_grad_rhs %[[G]], %arg1, %[[T]]
// CHECK-NEXT: %[[D:.*]] = nova.transpose %[[GT]]
// CHECK-NEXT: nova.accumulate_grad %arg0, %[[D]]
// CHECK-NEXT: return
func.func @layer(%w: !nova.tensor<f64>, %x: !nova.tensor<f64>) {
    nova.requires_grad %w : !nova.tensor<f64>
    %t = nova.transpose %w : !nova.tensor<f64>
    %y = nova.matmul %x, %t : !nova.tensor<f64>
    nova.backward %y : !nova.tensor<f64>
    return
}

// One tensor on both sides: the left side's gradient is added first, as the interpreter adds it
// CHECK-LABEL: func.func @both
// CHECK: %[[G:.*]] = nova.ones_like
// CHECK-NEXT: %[[L:.*]] = nova.matmul_grad_lhs %[[G]], %arg0, %arg0
// CHECK-NEXT: nova.accumulate_grad %arg0, %[[L]]
// CHECK-NEXT: %[[R:.*]] = nova.matmul_grad_rhs %[[G]], %arg0, %arg0
// CHECK-NEXT: nova.accumulate_grad %arg0, %[[R]]
func.func @both(%w: !nova.tensor<f64>) {
    nova.requires_grad %w : !nova.tensor<f64>
    %y = nova.matmul %w, %w : !nova.tensor<f64>
    nova.backward %y : !nova.tensor<f64>
    return
}
