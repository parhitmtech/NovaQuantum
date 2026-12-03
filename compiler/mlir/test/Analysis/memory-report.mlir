// RUN: nova-opt %s --nova-memory-report -o /dev/null 2>&1 | FileCheck %s

// --nova-memory-report lists each function's tensor allocations in order, with their lines. Reads, writes and prints
// allocate nothing; a function that allocates nothing prints nothing.

// CHECK-LABEL: nova-memory @product: 2 tensors allocated
func.func @product(%n: index) {
    // CHECK-NEXT: line [[@LINE+1]]: nova.zeros
    %a = nova.zeros %n, %n : !nova.tensor<f64>
    // CHECK-NEXT: line [[@LINE+1]]: nova.matmul
    %c = nova.matmul %a, %a : !nova.tensor<f64>
    nova.print %c : !nova.tensor<f64>
    return
}

// CHECK-NOT: nova-memory @reads
func.func @reads(%t: !nova.tensor<f64>, %i: index, %x: f64) -> f64 {
    nova.set %x, %t[%i] : !nova.tensor<f64>
    %r = nova.get %t[%i] : !nova.tensor<f64>
    return %r : f64
}

// A zeros in a loop is a new tensor every iteration
// CHECK-LABEL: nova-memory @fresh: 2 tensors allocated
func.func @fresh(%n: index) {
    %c0 = arith.constant 0 : index 
    %c1 = arith.constant 1 : index 
    // CHECK-NEXT: line [[@LINE+1]]: nova.ones
    %w = nova.ones %n, %n : !nova.tensor<f64>
    scf.for %i = %c0 to %n step %c1 {
        // CHECK-NEXT: line [[@LINE+1]]: nova.add (in a loop)
        %t = nova.add %w, %w : !nova.tensor<f64>
        nova.print %t : !nova.tensor<f64>
    }
    return
}