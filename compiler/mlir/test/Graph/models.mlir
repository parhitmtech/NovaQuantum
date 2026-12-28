// R3's ops (docs/GRAPH_IR.md): their result types, their folds, what --graph-decompose writes them in, and what
// --convert-graph-to-linalg makes of them
// RUN: nova-opt %s --split-input-file | FileCheck %s
// RUN: nova-opt %s --split-input-file --canonicalize | FileCheck %s --check-prefix=FOLD
// RUN: nova-opt %s --split-input-file --graph-decompose | FileCheck %s --check-prefix=DECOMPOSED
// RUN: nova-opt %s --split-input-file --graph-decompose --convert-graph-to-linalg | FileCheck %s --check-prefix=LINALG

// Each result's type is worked out from the operands': returning it as these types parses only if they agree
// CHECK-LABEL: func.func @types
func.func @types(%x: tensor<4x8xf32>, %y: tensor<4x2x8xf32>, %a: tensor<2x3xf32>, %b: tensor<?x3xf32>,
                 %table: tensor<32x16xf32>, %ids: tensor<5xi64>, %cube: tensor<10x4x2xf32>, %pairs: tensor<2x3xi32>,
                 %l: tensor<2x4x3xf32>, %r: tensor<2x3x8xf32>)
    -> (tensor<4x1xf32>, tensor<1x8xf32>, tensor<2x4x8xf32>, tensor<4x4xf32>, tensor<?x3xf32>, tensor<5x16xf32>,
        tensor<2x3x4x2xf32>, tensor<2x4x8xf32>) {
    // CHECK: graph.reduce_sum %{{.*}} along 1 : tensor<4x8xf32>
    %s = graph.reduce_sum %x along 1 : tensor<4x8xf32>
    %m = graph.reduce_max %x along 0 : tensor<4x8xf32>
    // CHECK: graph.permute %{{.*}} [1, 0, 2] : tensor<4x2x8xf32>
    %p = graph.permute %y [1, 0, 2] : tensor<4x2x8xf32>
    // CHECK: graph.slice %{{.*}} along 1 from 2 to 6 : tensor<4x8xf32>
    %c = graph.slice %x along 1 from 2 to 6 : tensor<4x8xf32>
    // CHECK: graph.concat %{{.*}}, %{{.*}} along 0 : tensor<2x3xf32>, tensor<?x3xf32>
    %j = graph.concat %a, %b along 0 : tensor<2x3xf32>, tensor<?x3xf32>
    // CHECK: graph.gather %{{.*}}[%{{.*}}] : tensor<32x16xf32>, tensor<5xi64>
    %e = graph.gather %table[%ids] : tensor<32x16xf32>, tensor<5xi64>
    %g = graph.gather %cube[%pairs] : tensor<10x4x2xf32>, tensor<2x3xi32>
    %mm = graph.matmul %l, %r : tensor<2x4x3xf32>, tensor<2x3x8xf32>
    return %s, %m, %p, %c, %j, %e, %g, %mm : tensor<4x1xf32>, tensor<1x8xf32>, tensor<2x4x8xf32>, tensor<4x4xf32>,
        tensor<?x3xf32>, tensor<5x16xf32>, tensor<2x3x4x2xf32>, tensor<2x4x8xf32>
}

// -----

// A reshape of a reshape is one; a reshape, broadcast or permute that changes nothing is its tensor
// FOLD-LABEL: func.func @folds
// FOLD-SAME: (%[[X:.*]]: tensor<4x8xf32>)
// FOLD-NEXT: %[[R:.*]] = graph.reshape %[[X]] : tensor<4x8xf32> -> tensor<32xf32>
// FOLD-NEXT: return %[[R]], %[[X]], %[[X]], %[[X]]
func.func @folds(%x: tensor<4x8xf32>) -> (tensor<32xf32>, tensor<4x8xf32>, tensor<4x8xf32>, tensor<4x8xf32>) {
    %a = graph.reshape %x : tensor<4x8xf32> -> tensor<2x16xf32>
    %b = graph.reshape %a : tensor<2x16xf32> -> tensor<32xf32>
    %c = graph.reshape %x : tensor<4x8xf32> -> tensor<4x8xf32>
    %d = graph.broadcast %x : tensor<4x8xf32> -> tensor<4x8xf32>
    %e = graph.permute %x [0, 1] : tensor<4x8xf32>
    return %b, %c, %d, %e : tensor<32xf32>, tensor<4x8xf32>, tensor<4x8xf32>, tensor<4x8xf32>
}

// -----

// softmax: the largest subtracted, e^x, then divided by its sum, each reduced value broadcast back
// DECOMPOSED-LABEL: func.func @softmax
// DECOMPOSED-NEXT: %[[M:.*]] = graph.reduce_max %[[X:.*]] along 1 : tensor<4x8xf32>
// DECOMPOSED-NEXT: %[[MB:.*]] = graph.broadcast %[[M]] : tensor<4x1xf32> -> tensor<4x8xf32>
// DECOMPOSED-NEXT: %[[S:.*]] = graph.sub %[[X]], %[[MB]]
// DECOMPOSED-NEXT: %[[E:.*]] = graph.exp %[[S]]
// DECOMPOSED-NEXT: %[[Z:.*]] = graph.reduce_sum %[[E]] along 1
// DECOMPOSED-NEXT: %[[ZB:.*]] = graph.broadcast %[[Z]]
// DECOMPOSED-NEXT: graph.div %[[E]], %[[ZB]]
func.func @softmax(%x: tensor<4x8xf32>) -> tensor<4x8xf32> {
    %p = graph.softmax %x along 1 : tensor<4x8xf32>
    return %p : tensor<4x8xf32>
}

// -----

// rms_norm: the mean of the squares divides by the width, as PyTorch's mean does; the weight becomes 1 x 8 and is
// repeated over the rows
// DECOMPOSED-LABEL: func.func @rms_norm
// DECOMPOSED: %[[N:.*]] = arith.constant dense<8.000000e+00> : tensor<4x1xf32>
// DECOMPOSED-NEXT: %[[SQ:.*]] = graph.mul %[[X:.*]], %[[X]]
// DECOMPOSED-NEXT: %[[SUM:.*]] = graph.reduce_sum %[[SQ]] along 1
// DECOMPOSED-NEXT: %[[MEAN:.*]] = graph.div %[[SUM]], %[[N]]
// DECOMPOSED: graph.add_scalar %[[MEAN]]
// DECOMPOSED-NEXT: graph.rsqrt
// DECOMPOSED: graph.reshape %{{.*}} : tensor<8xf32> -> tensor<1x8xf32>
// The weight's reshape and broadcast only move elements, so the product reads the weight itself, at column d1
// LINALG-DAG: affine_map<(d0, d1) -> (d1)>
// LINALG-LABEL: func.func @rms_norm
// LINALG-NOT: graph.
// LINALG: math.rsqrt
// LINALG-NOT: tensor.expand_shape
// LINALG: ins(%arg1, %{{[0-9]+}} : tensor<8xf32>, tensor<4x8xf32>)
// LINALG-NOT: graph.
func.func @rms_norm(%x: tensor<4x8xf32>, %w: tensor<8xf32>) -> tensor<4x8xf32> {
    %n = graph.rms_norm %x, %w eps 1.0e-05 : tensor<4x8xf32>, tensor<8xf32>
    return %n : tensor<4x8xf32>
}

// -----

// rope: one loop, rotate_half's halves a read and not a tensor. Element d1 reads x at d1 and its partner at
// (d1 + 2) mod 4, negated in the first half, and cos and sin at (position, d1), whatever the head.
// DECOMPOSED-LABEL: func.func @rope
// DECOMPOSED-NEXT: graph.rope
// LINALG-DAG: affine_map<(d0, d1, d2) -> (d0, d1, (d2 + 2) mod 4)>
// LINALG-DAG: affine_map<(d0, d1, d2) -> (d1, d2)>
// LINALG-LABEL: func.func @rope
// LINALG-NOT: tensor.extract_slice
// LINALG: ins(%arg0, %arg0, %arg1, %arg2 : tensor<3x5x4xf32>, tensor<3x5x4xf32>, tensor<5x4xf32>, tensor<5x4xf32>)
// LINALG: arith.cmpi ult
// LINALG: arith.negf
// LINALG: arith.select
// LINALG-NOT: tensor.insert_slice
func.func @rope(%x: tensor<3x5x4xf32>, %cos: tensor<5x4xf32>, %sin: tensor<5x4xf32>) -> tensor<3x5x4xf32> {
    %r = graph.rope %x, %cos, %sin : tensor<3x5x4xf32>, tensor<5x4xf32>, tensor<5x4xf32>
    return %r : tensor<3x5x4xf32>
}

// -----

// Grouped-query attention's repeated keys: a split, a broadcast and a join, which only move elements. The split and the
// broadcast are read through, a key head d0 read for query heads 2 * d0 and 2 * d0 + 1, but the join's map would
// divide (head floordiv 2), which tiling cannot cut (R4): so the repeat is made once, as one copy, the join after it is a
// free collapse_shape, and the product reads it plainly.
// LINALG-LABEL: func.func @shared_keys
// LINALG: linalg.generic
// LINALG-SAME: ins(%arg1 : tensor<2x5x4xf32>) outs(%{{[0-9]+}} : tensor<2x2x5x4xf32>)
// LINALG: tensor.collapse_shape %{{[0-9]+}} {{\[\[}}0, 1], [2], [3]] : tensor<2x2x5x4xf32> into tensor<4x5x4xf32>
// LINALG: linalg.fill
// LINALG-NEXT: linalg.generic
// LINALG-SAME: ins(%arg0, %collapsed : tensor<4x5x4xf32>, tensor<4x5x4xf32>)
// LINALG-NOT: floordiv
func.func @shared_keys(%q: tensor<4x5x4xf32>, %k: tensor<2x5x4xf32>) -> tensor<4x5x5xf32> {
    %k4 = graph.reshape %k : tensor<2x5x4xf32> -> tensor<2x1x5x4xf32>
    %kb = graph.broadcast %k4 : tensor<2x1x5x4xf32> -> tensor<2x2x5x4xf32>
    %kf = graph.reshape %kb : tensor<2x2x5x4xf32> -> tensor<4x5x4xf32>
    %kt = graph.permute %kf [0, 2, 1] : tensor<4x5x4xf32>
    %s = graph.matmul %q, %kt : tensor<4x5x4xf32>, tensor<4x4x5xf32>
    return %s : tensor<4x5x5xf32>
}

// -----

// A batched product: one loop for the batch, two for the result, the sum over k last
// LINALG-LABEL: func.func @batched
// LINALG: linalg.fill
// LINALG: linalg.generic
// LINALG-SAME: iterator_types = ["parallel", "parallel", "parallel", "reduction"]
// LINALG: arith.mulf
// LINALG-NEXT: arith.addf
func.func @batched(%l: tensor<2x4x3xf32>, %r: tensor<2x3x8xf32>) -> tensor<2x4x8xf32> {
    %m = graph.matmul %l, %r : tensor<2x4x3xf32>, tensor<2x3x8xf32>
    return %m : tensor<2x4x8xf32>
}

// -----

// A lookup reads the table at each id, which must be in it
// LINALG-LABEL: func.func @lookup
// LINALG: linalg.generic
// LINALG: arith.index_cast
// LINALG: cf.assert %{{.*}}, "graph.gather: an id outside the table"
// LINALG: tensor.extract
func.func @lookup(%table: tensor<32x16xf32>, %ids: tensor<5xi64>) -> tensor<5x16xf32> {
    %e = graph.gather %table[%ids] : tensor<32x16xf32>, tensor<5xi64>
    return %e : tensor<5x16xf32>
}
