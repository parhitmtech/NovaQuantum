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
