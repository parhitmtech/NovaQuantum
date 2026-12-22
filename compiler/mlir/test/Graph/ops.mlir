// The graph dialect's ops: printed as parsed, with each result's type worked out from its operands' (docs/GRAPH_IR.md)
// RUN: nova-opt %s | nova-opt | FileCheck %s
// RUN: nova-opt %s --mlir-print-op-generic | FileCheck %s --check-prefix=TYPES

// CHECK-LABEL: func.func @ops
func.func @ops(%t: !nova.tensor<f64>, %n: index, %k: f64) -> !nova.tensor<f64> {
    // CHECK: graph.import %{{.*}} : !nova.tensor<f64> -> tensor<?x?xf64>
    %x = graph.import %t : !nova.tensor<f64> -> tensor<?x?xf64>
    // CHECK: graph.zeros %{{.*}} : tensor<?x8xf64>
    %a = graph.zeros %n : tensor<?x8xf64>
    // CHECK: graph.ones : tensor<8x3xf64>
    %b = graph.ones : tensor<8x3xf64>
    // CHECK: graph.matmul %{{.*}}, %{{.*}} : tensor<?x8xf64>, tensor<8x3xf64>
    // TYPES: "graph.matmul"{{.*}} -> tensor<?x3xf64>
    %c = graph.matmul %a, %b : tensor<?x8xf64>, tensor<8x3xf64>
    // What is known of a size comes from either operand
    // TYPES: "graph.add"{{.*}} : (tensor<?x?xf64>, tensor<?x3xf64>) -> tensor<?x3xf64>
    %d = graph.add %x, %c : tensor<?x?xf64>, tensor<?x3xf64>
    // TYPES: "graph.transpose"{{.*}} -> tensor<3x?xf64>
    %e = graph.transpose %d : tensor<?x3xf64>
    // TYPES: "graph.sum_rows"{{.*}} -> tensor<1x3xf64>
    %row = graph.sum_rows %d : tensor<?x3xf64>
    // TYPES: "graph.broadcast_rows"{{.*}} -> tensor<?x3xf64>
    %f = graph.broadcast_rows %row, %x : tensor<1x3xf64>, tensor<?x?xf64>
    // TYPES: "graph.mse_loss"{{.*}} -> tensor<1x1xf64>
    %l = graph.mse_loss %f, %d : tensor<?x3xf64>, tensor<?x3xf64>
    // CHECK: graph.sigmoid %{{.*}} : tensor<3x?xf64>
    %g = graph.sigmoid %e : tensor<3x?xf64>
    // CHECK: graph.mul_scalar %{{.*}}, %{{.*}} : tensor<3x?xf64>
    %h = graph.mul_scalar %g, %k : tensor<3x?xf64>
    // CHECK: graph.export %{{.*}} : tensor<3x?xf64> -> !nova.tensor<f64>
    %r = graph.export %h : tensor<3x?xf64> -> !nova.tensor<f64>
    return %r : !nova.tensor<f64>
}

// Other ranks and f32, which the shape rules take already
// CHECK-LABEL: func.func @wide
func.func @wide(%a: tensor<2x?x5xf32>, %b: tensor<2x4x?xf32>) -> tensor<2x4x5xf32> {
    // TYPES: "graph.mul"{{.*}} -> tensor<2x4x5xf32>
    %c = graph.mul %a, %b : tensor<2x?x5xf32>, tensor<2x4x?xf32>
    return %c : tensor<2x4x5xf32>
}
