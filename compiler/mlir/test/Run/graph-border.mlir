// Values do not change when tensors do (docs/GRAPH_IR.md): a write to the tensor imported, or to one of a value's exports,
// shows in neither the value nor its other export
// RUN: nova-compile %s -o %t && %t | FileCheck %s
func.func @main() {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %three = arith.constant 3.0 : f64
    %nine = arith.constant 9.0 : f64
    %two = arith.constant 2.0 : f64
    %t = nova.zeros %c1, %c1 : !nova.tensor<f64>
    nova.set %three, %t[%c0, %c0] : !nova.tensor<f64>
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    nova.set %nine, %t[%c0, %c0] : !nova.tensor<f64>
    %y = graph.mul_scalar %x, %two : tensor<?x?xf64>
    %a = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    nova.set %nine, %a[%c0, %c0] : !nova.tensor<f64>
    %b = graph.export %y : tensor<?x?xf64> -> !nova.tensor<f64>
    %z = graph.mul_scalar %y, %two : tensor<?x?xf64>
    %c = graph.export %z : tensor<?x?xf64> -> !nova.tensor<f64>
    // CHECK: 9
    nova.print %a : !nova.tensor<f64>
    // CHECK: 6
    nova.print %b : !nova.tensor<f64>
    // CHECK: 12
    nova.print %c : !nova.tensor<f64>
    return
}
