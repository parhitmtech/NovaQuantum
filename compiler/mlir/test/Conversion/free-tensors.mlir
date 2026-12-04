// RUN: nova-opt %s --nova-free-tensors | FileCheck %s
// RUN: nova-opt %s --nova-free-tensors --nova-free-tensors | FileCheck %s

// --nova-free-tensors frees a tensor right after its last use, and leaves alone any that could still be reached

// %a's last use makes %b, and %b's is the print
// CHECK-LABEL: func.func @chain
func.func @chain(%n: index, %k: f64) {
    // CHECK: %[[A:.*]] = nova.zeros
    // CHECK-NEXT: %[[B:.*]] = nova.scale %[[A]]
    // CHECK-NEXT: nova.free %[[A]]
    // CHECK-NEXT: nova.print %[[B]]
    // CHECK-NEXT: nova.free %[[B]]
    // CHECK-NEXT: return
    %a = nova.zeros %n, %n : !nova.tensor<f64>
    %b = nova.scale %a, %k : !nova.tensor<f64>
    nova.print %b : !nova.tensor<f64>
    return
}

// A tensor made in a loop is freed there, in each iteration. One the loop uses is freed after the loop.
// CHECK-LABEL: func.func @loop
func.func @loop(%n: index) {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    // CHECK: %[[W:.*]] = nova.ones
    %w = nova.ones %n, %n : !nova.tensor<f64>
    // CHECK: scf.for
    scf.for %i = %c0 to %n step %c1 {
        // CHECK-NEXT: %[[T:.*]] = nova.add %[[W]], %[[W]]
        // CHECK-NEXT: nova.print %[[T]]
        // CHECK-NEXT: nova.free %[[T]]
        // CHECK-NEXT: }
        %t = nova.add %w, %w : !nova.tensor<f64>
        nova.print %t : !nova.tensor<f64>
    }
    // CHECK-NEXT: nova.free %[[W]]
    return
}

// Not freed: an argument (the caller's), a returned tensor, one given to a call, and one a loop carries
// CHECK-LABEL: func.func @kept
// CHECK-NOT: nova.free
// CHECK: return
func.func @kept(%t: !nova.tensor<f64>, %n: index) -> !nova.tensor<f64> {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    nova.print %t : !nova.tensor<f64>
    %a = nova.zeros %n, %n : !nova.tensor<f64>
    %b = func.call @kept(%a, %n) : (!nova.tensor<f64>, index) -> !nova.tensor<f64>
    %init = nova.ones %n, %n : !nova.tensor<f64>
    %r = scf.for %i = %c0 to %n step %c1 iter_args(%x = %init) -> (!nova.tensor<f64>) {
        %next = nova.add %x, %x : !nova.tensor<f64>
        scf.yield %next : !nova.tensor<f64>
    }
    %out = nova.add %b, %r : !nova.tensor<f64>
    return %out : !nova.tensor<f64>
}
