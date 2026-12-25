// Tensor code as graphs (docs/GRAPH_IR.md, R2): the ops whose shapes are proved fit, and nothing else
// RUN: nova-opt %s --split-input-file --nova-capture-graphs | FileCheck %s
// RUN: nova-opt %s --split-input-file --nova-capture-graphs --convert-graph-to-nova | FileCheck %s --check-prefix=LOWERED

// One run, so the sizes are numbers; x + b with b a row repeats the row; only the result is exported. Lowered, the two
// equal products are one, and the function writes nothing, so nothing is copied.
// CHECK-LABEL: func.func @step
// CHECK-NEXT: %[[X:.*]] = graph.import %arg0 : !nova.tensor<f64> -> tensor<4x3xf64>
// CHECK-NEXT: %[[W:.*]] = graph.import %arg1 : !nova.tensor<f64> -> tensor<3x2xf64>
// CHECK-NEXT: %[[P:.*]] = graph.matmul %[[X]], %[[W]]
// CHECK-NEXT: %[[B:.*]] = graph.import %arg2 : !nova.tensor<f64> -> tensor<1x2xf64>
// CHECK-NEXT: %[[R:.*]] = graph.broadcast_rows %[[B]], %[[P]]
// CHECK-NEXT: graph.add %[[P]], %[[R]]
// CHECK-NEXT: graph.relu
// CHECK-NEXT: graph.matmul %[[X]], %[[W]]
// CHECK-NEXT: graph.broadcast_rows %[[B]]
// CHECK-NEXT: graph.add
// CHECK-NEXT: graph.relu
// CHECK-NEXT: %[[S:.*]] = graph.add
// CHECK-NEXT: %[[OUT:.*]] = graph.export %[[S]]
// CHECK-NEXT: return %[[OUT]]
// LOWERED-LABEL: func.func @step
// LOWERED-NEXT: %[[P:.*]] = nova.matmul %arg0, %arg1
// LOWERED-NEXT: %[[A:.*]] = nova.add %[[P]], %arg2
// LOWERED-NEXT: %[[R:.*]] = nova.relu %[[A]]
// LOWERED-NEXT: %[[S:.*]] = nova.add %[[R]], %[[R]]
// LOWERED-NEXT: return %[[S]]
func.func @step(%x: !nova.tensor<f64>, %w: !nova.tensor<f64>, %b: !nova.tensor<f64>) -> !nova.tensor<f64> {
    %0 = nova.matmul %x, %w : !nova.tensor<f64>
    %1 = nova.add %0, %b : !nova.tensor<f64>
    %2 = nova.relu %1 : !nova.tensor<f64>
    %3 = nova.matmul %x, %w : !nova.tensor<f64>
    %4 = nova.add %3, %b : !nova.tensor<f64>
    %5 = nova.relu %4 : !nova.tensor<f64>
    %6 = nova.add %2, %5 : !nova.tensor<f64>
    return %6 : !nova.tensor<f64>
}

func.func @main() {
    %c1 = arith.constant 1 : index
    %c2 = arith.constant 2 : index
    %c3 = arith.constant 3 : index
    %c4 = arith.constant 4 : index
    %x = nova.ones %c4, %c3 : !nova.tensor<f64>
    %w = nova.ones %c3, %c2 : !nova.tensor<f64>
    %b = nova.zeros %c1, %c2 : !nova.tensor<f64>
    %y = call @step(%x, %w, %b) : (!nova.tensor<f64>, !nova.tensor<f64>, !nova.tensor<f64>) -> !nova.tensor<f64>
    nova.print %y : !nova.tensor<f64>
    return
}

// -----

// Two runs with different rows: the rows are ?, the columns 3
// CHECK-LABEL: func.func @twice
// CHECK: graph.import %arg0 : !nova.tensor<f64> -> tensor<?x3xf64>
func.func @twice(%x: !nova.tensor<f64>) -> !nova.tensor<f64> {
    %0 = nova.tanh %x : !nova.tensor<f64>
    return %0 : !nova.tensor<f64>
}

func.func @main() {
    %c2 = arith.constant 2 : index
    %c3 = arith.constant 3 : index
    %c5 = arith.constant 5 : index
    %a = nova.ones %c2, %c3 : !nova.tensor<f64>
    %b = nova.ones %c5, %c3 : !nova.tensor<f64>
    %ya = call @twice(%a) : (!nova.tensor<f64>) -> !nova.tensor<f64>
    %yb = call @twice(%b) : (!nova.tensor<f64>) -> !nova.tensor<f64>
    nova.print %ya : !nova.tensor<f64>
    nova.print %yb : !nova.tensor<f64>
    return
}

// -----

// Shapes that do not fit, or that cannot be told, stay nova ops, with the runtime's error
// CHECK-LABEL: func.func @main(%arg0: index)
// CHECK: nova.add
// CHECK-NOT: graph.
// CHECK: nova.relu
// CHECK-NOT: graph.
func.func @main(%n: index) {
    %c2 = arith.constant 2 : index
    %c3 = arith.constant 3 : index
    %a = nova.ones %c2, %c3 : !nova.tensor<f64>
    %b = nova.ones %c3, %c2 : !nova.tensor<f64>
    %s = nova.add %a, %b : !nova.tensor<f64>
    nova.print %s : !nova.tensor<f64>
    %u = func.call @unknown() : () -> !nova.tensor<f64>
    %r = nova.relu %u : !nova.tensor<f64>
    nova.print %r : !nova.tensor<f64>
    return
}
func.func private @unknown() -> !nova.tensor<f64>

// -----

// A write cuts the graph: after it, the tensor is imported again, and the value made before is read through its export
// CHECK-LABEL: func.func @main
// CHECK: %[[X1:.*]] = graph.import %[[X:.*]] : !nova.tensor<f64> -> tensor<2x2xf64>
// CHECK-NEXT: %[[Y:.*]] = graph.relu %[[X1]]
// CHECK-NEXT: %[[E:.*]] = graph.export %[[Y]]
// CHECK-NEXT: nova.set
// CHECK-NEXT: %[[X2:.*]] = graph.import %[[X]]
// CHECK-NEXT: %[[Y2:.*]] = graph.import %[[E]]
// CHECK-NEXT: graph.add %[[X2]], %[[Y2]]
func.func @main() {
    %c0 = arith.constant 0 : index
    %c2 = arith.constant 2 : index
    %v = arith.constant 5.0 : f64
    %x = nova.ones %c2, %c2 : !nova.tensor<f64>
    %y = nova.relu %x : !nova.tensor<f64>
    nova.set %v, %y[%c0, %c0] : !nova.tensor<f64>
    %z = nova.add %x, %y : !nova.tensor<f64>
    nova.print %z : !nova.tensor<f64>
    return
}

// -----

// A function that calls itself is not followed, so its shapes are not known
// CHECK-LABEL: func.func @again
// CHECK-NOT: graph.
// CHECK: return
func.func @again(%x: !nova.tensor<f64>, %n: i32) -> !nova.tensor<f64> {
    %zero = arith.constant 0 : i32
    %one = arith.constant 1 : i32
    %done = arith.cmpi eq, %n, %zero : i32
    %r = scf.if %done -> !nova.tensor<f64> {
        scf.yield %x : !nova.tensor<f64>
    } else {
        %y = nova.relu %x : !nova.tensor<f64>
        %m = arith.subi %n, %one : i32
        %z = func.call @again(%y, %m) : (!nova.tensor<f64>, i32) -> !nova.tensor<f64>
        scf.yield %z : !nova.tensor<f64>
    }
    return %r : !nova.tensor<f64>
}

func.func @main() {
    %c2 = arith.constant 2 : index
    %three = arith.constant 3 : i32
    %x = nova.ones %c2, %c2 : !nova.tensor<f64>
    %y = call @again(%x, %three) : (!nova.tensor<f64>, i32) -> !nova.tensor<f64>
    nova.print %y : !nova.tensor<f64>
    return
}
