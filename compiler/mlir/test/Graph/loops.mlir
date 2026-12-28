// Graphs compiled to loops (docs/GRAPH_IR.md, R4): --nova-graph-loops makes each graph whose sizes are numbers a function
// of its own, called where its first export was, and leaves the rest for --convert-graph-to-nova
// RUN: nova-opt %s --split-input-file --nova-graph-loops | FileCheck %s

// The function takes the tensors imported, each once, then the numbers; makes its exports first; reads each import's
// elements in place (x, imported twice, once), and writes each export's value into its own tensor's elements
// CHECK-LABEL: func.func @step
// CHECK-SAME: (%[[X:.*]]: !nova.tensor<f64>, %[[W:.*]]: !nova.tensor<f64>, %[[K:.*]]: f64)
// CHECK-NEXT: %[[CALL:.*]]:2 = call @nova_graph(%[[X]], %[[W]], %[[K]])
// CHECK-NOT: graph.
// CHECK: return %[[CALL]]#0, %[[CALL]]#1
// CHECK: func.func private @nova_graph(%[[TX:.*]]: !nova.tensor<f64>, %[[TW:.*]]: !nova.tensor<f64>, %[[TK:.*]]: f64)
// CHECK-SAME: -> (!nova.tensor<f64>, !nova.tensor<f64>) attributes {nova.graph_loops}
// CHECK: arith.constant 4 : index
// CHECK-NEXT: arith.constant 2 : index
// CHECK-NEXT: %[[OUT0:.*]] = nova.zeros
// CHECK: %[[OUT1:.*]] = nova.zeros
// CHECK: %[[MX:.*]] = nova.elements %[[TX]] : !nova.tensor<f64> -> memref<4x3xf64>
// CHECK-NEXT: %[[VX:.*]] = bufferization.to_tensor %[[MX]] restrict : memref<4x3xf64>
// CHECK: %[[MW:.*]] = nova.elements %[[TW]] : !nova.tensor<f64> -> memref<3x2xf64>
// CHECK-NEXT: %[[VW:.*]] = bufferization.to_tensor %[[MW]] restrict
// CHECK: %[[T:.*]] = graph.add %[[VX]], %[[VX]]
// CHECK: %[[P:.*]] = graph.matmul %[[T]], %[[VW]]
// CHECK: %[[S:.*]] = graph.mul_scalar %[[P]], %[[TK]]
// CHECK: %[[R:.*]] = graph.relu %[[S]]
// CHECK: %[[M0:.*]] = nova.elements %[[OUT0]] : !nova.tensor<f64> -> memref<4x2xf64>
// CHECK-NEXT: bufferization.materialize_in_destination %[[S]] in restrict writable %[[M0]]
// CHECK: %[[M1:.*]] = nova.elements %[[OUT1]]
// CHECK-NEXT: bufferization.materialize_in_destination %[[R]] in restrict writable %[[M1]]
// CHECK: return %[[OUT0]], %[[OUT1]]
func.func @step(%x: !nova.tensor<f64>, %w: !nova.tensor<f64>, %k: f64) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    %a = graph.import %x : !nova.tensor<f64> -> tensor<4x3xf64>
    %b = graph.import %w : !nova.tensor<f64> -> tensor<3x2xf64>
    %again = graph.import %x : !nova.tensor<f64> -> tensor<4x3xf64>
    %t = graph.add %a, %again : tensor<4x3xf64>, tensor<4x3xf64>
    %p = graph.matmul %t, %b : tensor<4x3xf64>, tensor<3x2xf64>
    %s = graph.mul_scalar %p, %k : tensor<4x2xf64>
    %e = graph.export %s : tensor<4x2xf64> -> !nova.tensor<f64>
    %r = graph.relu %s : tensor<4x2xf64>
    %f = graph.export %r : tensor<4x2xf64> -> !nova.tensor<f64>
    return %e, %f : !nova.tensor<f64>, !nova.tensor<f64>
}

// -----

// A size known only at run time: left as it is
// CHECK-LABEL: func.func @rows
// CHECK: graph.import
// CHECK: graph.export
// CHECK-NOT: nova_graph
func.func @rows(%x: !nova.tensor<f64>) -> !nova.tensor<f64> {
    %a = graph.import %x : !nova.tensor<f64> -> tensor<?x3xf64>
    %r = graph.relu %a : tensor<?x3xf64>
    %e = graph.export %r : tensor<?x3xf64> -> !nova.tensor<f64>
    return %e : !nova.tensor<f64>
}

// -----

// A write between the import and the first export: the graph must read the tensor as it was, so it stays for
// --convert-graph-to-nova, which copies it
// CHECK-LABEL: func.func @written
// CHECK: graph.import
// CHECK: nova.set
// CHECK: graph.export
// CHECK-NOT: nova_graph
func.func @written(%x: !nova.tensor<f64>, %v: f64) -> !nova.tensor<f64> {
    %c0 = arith.constant 0 : index
    %a = graph.import %x : !nova.tensor<f64> -> tensor<2x2xf64>
    nova.set %v, %x[%c0, %c0] : !nova.tensor<f64>
    %r = graph.relu %a : tensor<2x2xf64>
    %e = graph.export %r : tensor<2x2xf64> -> !nova.tensor<f64>
    return %e : !nova.tensor<f64>
}

// -----

// An import after the first export: the call, there, would come before it
// CHECK-LABEL: func.func @late
// CHECK: graph.export
// CHECK: graph.import
// CHECK-NOT: nova_graph
func.func @late(%x: !nova.tensor<f64>, %y: !nova.tensor<f64>) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    %a = graph.import %x : !nova.tensor<f64> -> tensor<2x2xf64>
    %r = graph.relu %a : tensor<2x2xf64>
    %e = graph.export %r : tensor<2x2xf64> -> !nova.tensor<f64>
    %b = graph.import %y : !nova.tensor<f64> -> tensor<2x2xf64>
    %s = graph.add %r, %b : tensor<2x2xf64>, tensor<2x2xf64>
    %f = graph.export %s : tensor<2x2xf64> -> !nova.tensor<f64>
    return %e, %f : !nova.tensor<f64>, !nova.tensor<f64>
}

// -----

// The first export used before the second is made: the call goes where the first was, before that use
// CHECK-LABEL: func.func @between
// CHECK-NEXT: %[[CALL:.*]]:2 = call @nova_graph
// CHECK-NEXT: nova.print %[[CALL]]#0
// CHECK-NEXT: return %[[CALL]]#1
func.func @between(%x: !nova.tensor<f64>) -> !nova.tensor<f64> {
    %a = graph.import %x : !nova.tensor<f64> -> tensor<2x2xf64>
    %r = graph.relu %a : tensor<2x2xf64>
    %e = graph.export %r : tensor<2x2xf64> -> !nova.tensor<f64>
    nova.print %e : !nova.tensor<f64>
    %s = graph.tanh %r : tensor<2x2xf64>
    %f = graph.export %s : tensor<2x2xf64> -> !nova.tensor<f64>
    return %f : !nova.tensor<f64>
}

// -----

// Two graphs, the second importing what the first exported after a write to it: a Nova tensor between them, not one
// graph, so each is a function of its own, and the write stays between the two calls
// CHECK-LABEL: func.func @chained
// CHECK: %[[A:.*]] = call @nova_graph(
// CHECK-NEXT: nova.set %{{.*}}, %[[A]]
// CHECK-NEXT: %[[B:.*]] = call @nova_graph_0(%[[A]])
// CHECK-NEXT: return %[[B]]
func.func @chained(%x: !nova.tensor<f64>, %v: f64) -> !nova.tensor<f64> {
    %c0 = arith.constant 0 : index
    %a = graph.import %x : !nova.tensor<f64> -> tensor<2x2xf64>
    %r = graph.relu %a : tensor<2x2xf64>
    %e = graph.export %r : tensor<2x2xf64> -> !nova.tensor<f64>
    nova.set %v, %e[%c0, %c0] : !nova.tensor<f64>
    %b = graph.import %e : !nova.tensor<f64> -> tensor<2x2xf64>
    %s = graph.tanh %b : tensor<2x2xf64>
    %f = graph.export %s : tensor<2x2xf64> -> !nova.tensor<f64>
    return %f : !nova.tensor<f64>
}
