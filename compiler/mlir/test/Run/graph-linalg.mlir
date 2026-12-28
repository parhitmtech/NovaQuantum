// R1's ops through linalg (docs/GRAPH_IR.md, R3), in f64, and f32 through graph.convert: the numbers Nova's runtime
// gives for them
// RUN: nova-opt %s --graph-decompose --convert-graph-to-linalg | %graph_to_llvm | %graph_run | FileCheck %s
// RUN: nova-opt %s --graph-decompose --convert-graph-to-linalg --graph-fuse | %graph_to_llvm | %graph_run | FileCheck %s
// RUN: nova-opt %s %graph_tile=2 | %graph_to_llvm | %graph_run | FileCheck %s
func.func private @printMemrefF64(tensor<*xf64>)
func.func private @printMemrefF32(tensor<*xf32>)

func.func @show(%t: tensor<?x?xf64>) {
    %u = tensor.cast %t : tensor<?x?xf64> to tensor<*xf64>
    call @printMemrefF64(%u) : (tensor<*xf64>) -> ()
    return
}

func.func @main() {
    %x = arith.constant dense<[[1.0, -2.0, 0.0], [3.0, 0.5, -1.0]]> : tensor<2x3xf64>
    %t = arith.constant dense<[[0.0, -2.0, 1.0], [3.0, 1.5, 1.0]]> : tensor<2x3xf64>
    %two = arith.constant 2.0 : f64
    %c2 = arith.constant 2 : index
    // CHECK: {{\[\[}}1,   0,   0],
    // CHECK-NEXT: [3,   0.5,   0]]
    %r = graph.relu %x : tensor<2x3xf64>
    %r1 = tensor.cast %r : tensor<2x3xf64> to tensor<?x?xf64>
    call @show(%r1) : (tensor<?x?xf64>) -> ()
    // zeros (1 x 2, its size given) and ones joined along the columns
    // CHECK: {{\[\[}}0,   0,   1,   1]]
    %z = graph.zeros %c2 : tensor<1x?xf64>
    %o = graph.ones : tensor<1x2xf64>
    %j = graph.concat %z, %o along 1 : tensor<1x?xf64>, tensor<1x2xf64>
    %j1 = tensor.cast %j : tensor<1x?xf64> to tensor<?x?xf64>
    call @show(%j1) : (tensor<?x?xf64>) -> ()
    // 2 * sigmoid(v) - 1, which is tanh(v / 2): tanh(0.5) = 0.462117
    // CHECK: {{\[\[}}0,   0.462117,   -0.462117]]
    %v = arith.constant dense<[[0.0, 1.0, -1.0]]> : tensor<1x3xf64>
    %minus = arith.constant -1.0 : f64
    %sg = graph.sigmoid %v : tensor<1x3xf64>
    %sc = graph.mul_scalar %sg, %two : tensor<1x3xf64>
    %sa = graph.add_scalar %sc, %minus : tensor<1x3xf64>
    %sa1 = tensor.cast %sa : tensor<1x3xf64> to tensor<?x?xf64>
    call @show(%sa1) : (tensor<?x?xf64>) -> ()
    // the mean of (x - t)^2: (1 + 0 + 1 + 0 + 1 + 4) / 6 = 7 / 6
    // CHECK: {{\[\[}}1.16667]]
    %l = graph.mse_loss %x, %t : tensor<2x3xf64>, tensor<2x3xf64>
    %l1 = tensor.cast %l : tensor<1x1xf64> to tensor<?x?xf64>
    call @show(%l1) : (tensor<?x?xf64>) -> ()
    // sum_rows, then the row added to every row of x's transpose's transpose
    // CHECK: {{\[\[}}5,   -3.5,   -1],
    // CHECK-NEXT: [7,   -1,   -2]]
    %sr = graph.sum_rows %x : tensor<2x3xf64>
    %tt = graph.transpose %x : tensor<2x3xf64>
    %x2 = graph.transpose %tt : tensor<3x2xf64>
    %b = graph.broadcast_rows %sr, %x2 : tensor<1x3xf64>, tensor<2x3xf64>
    %sum = graph.add %x2, %b : tensor<2x3xf64>, tensor<2x3xf64>
    %s1 = tensor.cast %sum : tensor<2x3xf64> to tensor<?x?xf64>
    call @show(%s1) : (tensor<?x?xf64>) -> ()
    // a permutation that is not its own inverse: result[i, j, k] is p[j, k, i]
    // CHECK: {{\[\[}}1,   4],
    // CHECK-NEXT: [2,   5],
    // CHECK-NEXT: [3,   6]]
    %p = arith.constant dense<[[[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]]]> : tensor<1x2x3xf64>
    %pp = graph.permute %p [2, 0, 1] : tensor<1x2x3xf64>
    %pf = graph.reshape %pp : tensor<3x1x2xf64> -> tensor<3x2xf64>
    %p1 = tensor.cast %pf : tensor<3x2xf64> to tensor<?x?xf64>
    call @show(%p1) : (tensor<?x?xf64>) -> ()
    // the same permutation read by a loop (R4: through its map, no copy made), and a slice read the same way
    // CHECK: {{\[\[}}-1,   -4],
    // CHECK-NEXT: [-2,   -5],
    // CHECK-NEXT: [-3,   -6]]
    %pn = graph.neg %pp : tensor<3x1x2xf64>
    %pnf = graph.reshape %pn : tensor<3x1x2xf64> -> tensor<3x2xf64>
    %pn1 = tensor.cast %pnf : tensor<3x2xf64> to tensor<?x?xf64>
    call @show(%pn1) : (tensor<?x?xf64>) -> ()
    // CHECK: {{\[\[}}2,   -0],
    // CHECK-NEXT: [-0.5,   1]]
    %cols = graph.slice %x along 1 from 1 to 3 : tensor<2x3xf64>
    %colsn = graph.neg %cols : tensor<2x2xf64>
    %cn1 = tensor.cast %colsn : tensor<2x2xf64> to tensor<?x?xf64>
    call @show(%cn1) : (tensor<?x?xf64>) -> ()
    // the largest of numbers all below 0, and of a row with -0 and 0
    // CHECK: {{\[\[}}-1],
    // CHECK-NEXT: [0]]
    %neg = arith.constant dense<[[-3.0, -1.0, -2.0], [-0.0, 0.0, -5.0]]> : tensor<2x3xf64>
    %mx = graph.reduce_max %neg along 1 : tensor<2x3xf64>
    %m1 = tensor.cast %mx : tensor<2x1xf64> to tensor<?x?xf64>
    call @show(%m1) : (tensor<?x?xf64>) -> ()
    // f64 to f32 and back: 0.1 is not a float, so it comes back as the float nearest it
    // CHECK: {{\[\[}}0.1]]
    %tenth = arith.constant dense<[[0.1]]> : tensor<1x1xf64>
    %f = graph.convert %tenth : tensor<1x1xf64> -> tensor<1x1xf32>
    %uf = tensor.cast %f : tensor<1x1xf32> to tensor<*xf32>
    call @printMemrefF32(%uf) : (tensor<*xf32>) -> ()
    return
}
