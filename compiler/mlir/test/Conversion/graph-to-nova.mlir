// Graphs lowered to nova ops (docs/GRAPH_IR.md): tidied while pure, and values kept apart from tensors that change
// RUN: nova-opt %s --convert-graph-to-nova -split-input-file -verify-diagnostics | FileCheck %s

// Nothing here writes a tensor, so the imports are the tensors themselves. The two products are one, and the row goes to
// nova.add as it is.
// CHECK-LABEL: func.func @layer
// CHECK-SAME: (%[[T:.*]]: !nova.tensor<f64>, %[[W:.*]]: !nova.tensor<f64>)
func.func @layer(%t: !nova.tensor<f64>, %w: !nova.tensor<f64>) -> !nova.tensor<f64> {
    // CHECK-NOT: graph.
    // CHECK-NOT: nova.scale
    // CHECK: %[[P:.*]] = nova.matmul %[[T]], %[[W]]
    // CHECK-NOT: nova.matmul
    // CHECK: %[[ROW:.*]] = nova.sum_rows %[[P]]
    // CHECK-NOT: nova.broadcast_rows
    // CHECK: %[[S:.*]] = nova.add %[[P]], %[[ROW]]
    // CHECK: %[[R:.*]] = nova.relu %[[S]]
    // CHECK: return %[[R]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %y = graph.import %w : !nova.tensor<f64> -> tensor<?x?xf64>
    %p = graph.matmul %x, %y : tensor<?x?xf64>, tensor<?x?xf64>
    %q = graph.matmul %x, %y : tensor<?x?xf64>, tensor<?x?xf64>
    %row = graph.sum_rows %q : tensor<?x?xf64>
    %b = graph.broadcast_rows %row, %p : tensor<1x?xf64>, tensor<?x?xf64>
    %s = graph.add %p, %b : tensor<?x?xf64>, tensor<?x?xf64>
    %r = graph.relu %s : tensor<?x?xf64>
    %out = graph.export %r : tensor<?x?xf64> -> !nova.tensor<f64>
    return %out : !nova.tensor<f64>
}

// -----

// The tensor changes after the import, so the value is a copy
// CHECK-LABEL: func.func @written
// CHECK-SAME: (%[[T:.*]]: !nova.tensor<f64>
func.func @written(%t: !nova.tensor<f64>, %i: index, %v: f64) -> !nova.tensor<f64> {
    // CHECK: %[[COPY:.*]] = nova.scale %[[T]]
    // CHECK: nova.set %{{.*}}, %[[T]]
    // CHECK: nova.tanh %[[COPY]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    nova.set %v, %t[%i, %i] : !nova.tensor<f64>
    %y = graph.tanh %x : tensor<?x?xf64>
    %out = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    return %out : !nova.tensor<f64>
}

// -----

// An import exported again is a new tensor, not the one imported
// CHECK-LABEL: func.func @through
// CHECK-SAME: (%[[T:.*]]: !nova.tensor<f64>)
func.func @through(%t: !nova.tensor<f64>) -> !nova.tensor<f64> {
    // CHECK: %[[COPY:.*]] = nova.scale %[[T]]
    // CHECK: return %[[COPY]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %out = graph.export %x : tensor<?x?xf64> -> !nova.tensor<f64>
    return %out : !nova.tensor<f64>
}

// -----

// Two exports of one value are two tensors: the program may change one
// CHECK-LABEL: func.func @twice
func.func @twice(%t: !nova.tensor<f64>) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    // CHECK: %[[Y:.*]] = nova.tanh
    // CHECK: %[[A:.*]] = nova.scale %[[Y]]
    // CHECK: %[[B:.*]] = nova.scale %[[Y]]
    // CHECK: return %[[A]], %[[B]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %y = graph.tanh %x : tensor<?x?xf64>
    %a = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    %b = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    return %a, %b : !nova.tensor<f64>, !nova.tensor<f64>
}

// -----

func.func @floats(%t: !nova.tensor<f32>) {
    // expected-error @below {{graph tensors of 'f32' are not on Nova's runtime, which holds f64: --convert-graph-to-linalg runs them}}
    %x = graph.import %t : !nova.tensor<f32> -> tensor<?x?xf32>
    return
}

// -----

// R3's ops run through linalg, not on Nova's runtime
func.func @model(%t: !nova.tensor<f64>) {
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    // expected-error @below {{graph.softmax is not on Nova's runtime: --convert-graph-to-linalg runs it}}
    %y = graph.softmax %x along 1 : tensor<?x?xf64>
    return
}

// -----

// nova.sub takes a row on the right only: on the left, its rows are written out
// CHECK-LABEL: func.func @row_first
func.func @row_first(%t: !nova.tensor<f64>) -> !nova.tensor<f64> {
    // CHECK: %[[ROW:.*]] = nova.sum_rows %[[T:.*]] :
    // CHECK: %[[ROWS:.*]] = nova.broadcast_rows %[[ROW]], %[[T]]
    // CHECK: nova.sub %[[ROWS]], %[[T]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %row = graph.sum_rows %x : tensor<?x?xf64>
    %b = graph.broadcast_rows %row, %x : tensor<1x?xf64>, tensor<?x?xf64>
    %s = graph.sub %b, %x : tensor<?x?xf64>, tensor<?x?xf64>
    %out = graph.export %s : tensor<?x?xf64> -> !nova.tensor<f64>
    return %out : !nova.tensor<f64>
}

// -----

// The tensor changes only after the graph's last read of it, so nothing is copied
// CHECK-LABEL: func.func @written_after
// CHECK-SAME: (%[[T:.*]]: !nova.tensor<f64>
func.func @written_after(%t: !nova.tensor<f64>, %i: index, %v: f64) -> !nova.tensor<f64> {
    // CHECK-NOT: nova.scale
    // CHECK: %[[Y:.*]] = nova.tanh %[[T]]
    // CHECK-NEXT: nova.set %{{.*}}, %[[T]]
    // CHECK-NEXT: return %[[Y]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %y = graph.tanh %x : tensor<?x?xf64>
    %out = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    nova.set %v, %t[%i, %i] : !nova.tensor<f64>
    return %out : !nova.tensor<f64>
}

// -----

// One export of a value the graph reads again: its own tensor, as nothing writes one in between; once something may, a
// copy
// CHECK-LABEL: func.func @read_again
func.func @read_again(%t: !nova.tensor<f64>, %i: index, %v: f64) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    // CHECK-NOT: nova.scale
    // CHECK: %[[Y:.*]] = nova.tanh
    // CHECK-NEXT: %[[Z:.*]] = nova.relu %[[Y]]
    // CHECK-NEXT: return %[[Y]], %[[Z]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %y = graph.tanh %x : tensor<?x?xf64>
    %a = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    %z = graph.relu %y : tensor<?x?xf64>
    %b = graph.export %z : tensor<?x?xf64> -> !nova.tensor<f64>
    return %a, %b : !nova.tensor<f64>, !nova.tensor<f64>
}

// CHECK-LABEL: func.func @written_between
func.func @written_between(%t: !nova.tensor<f64>, %i: index, %v: f64) -> !nova.tensor<f64> {
    // CHECK: %[[Y:.*]] = nova.tanh
    // CHECK-NEXT: arith.constant 1.0
    // CHECK-NEXT: %[[A:.*]] = nova.scale %[[Y]]
    // CHECK-NEXT: nova.set %{{.*}}, %[[A]]
    // CHECK-NEXT: nova.relu %[[Y]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %y = graph.tanh %x : tensor<?x?xf64>
    %a = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    nova.set %v, %a[%i, %i] : !nova.tensor<f64>
    %z = graph.relu %y : tensor<?x?xf64>
    %b = graph.export %z : tensor<?x?xf64> -> !nova.tensor<f64>
    return %b : !nova.tensor<f64>
}

// -----

// Exports that only nova ops read share the value's tensor, however many. One returned, or given to an op that does not
// say what it does to memory (nova.print), is a copy.
// CHECK-LABEL: func.func @shared
func.func @shared(%t: !nova.tensor<f64>) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    // CHECK: %[[Y:.*]] = nova.tanh
    // CHECK-NEXT: %[[S:.*]] = nova.sigmoid %[[Y]]
    // CHECK-NEXT: %[[R:.*]] = nova.relu %[[Y]]
    // CHECK-NEXT: arith.constant 1.0
    // CHECK-NEXT: %[[P:.*]] = nova.scale %[[Y]]
    // CHECK-NEXT: nova.print %[[P]]
    // CHECK-NEXT: arith.constant 1.0
    // CHECK-NEXT: %[[C:.*]] = nova.scale %[[Y]]
    // CHECK-NEXT: return %[[C]], %[[S]]
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    %y = graph.tanh %x : tensor<?x?xf64>
    %a = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    %s = nova.sigmoid %a : !nova.tensor<f64>
    %b = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    %r = nova.relu %b : !nova.tensor<f64>
    %p = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    nova.print %p : !nova.tensor<f64>
    %c = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    return %c, %s : !nova.tensor<f64>, !nova.tensor<f64>
}
