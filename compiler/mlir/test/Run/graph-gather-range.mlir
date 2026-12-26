// An id outside the table stops the program (docs/GRAPH_IR.md, R3), before anything after the lookup runs. The message
// goes to cf.assert's puts, which abort does not flush when stdout is a pipe, so only the stop is checked here; the
// message is checked in the IR (Graph/models.mlir).
// RUN: nova-opt %s --convert-graph-to-linalg | %graph_to_llvm > %t.ll
// RUN: not --crash %graph_run %t.ll > %t.out
// RUN: FileCheck %s --allow-empty < %t.out
// CHECK-NOT: 3
func.func private @printMemrefF32(tensor<*xf32>)
func.func @main() {
    %table = arith.constant dense<[[1.0, 2.0], [3.0, 4.0]]> : tensor<2x2xf32>
    %ids = arith.constant dense<[1, 2]> : tensor<2xi64>
    %e = graph.gather %table[%ids] : tensor<2x2xf32>, tensor<2xi64>
    %u = tensor.cast %e : tensor<2x2xf32> to tensor<*xf32>
    call @printMemrefF32(%u) : (tensor<*xf32>) -> ()
    return
}
