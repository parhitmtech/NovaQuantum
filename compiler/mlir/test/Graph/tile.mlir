// Fusion without recomputing, and tiles that fit the cache (docs/GRAPH_IR.md, R4)
// RUN: nova-opt %s --split-input-file --graph-decompose --convert-graph-to-linalg --graph-fuse --canonicalize --cse \
// RUN:   | FileCheck %s --check-prefix=FUSE
// RUN: nova-opt %s --split-input-file --graph-decompose --convert-graph-to-linalg --graph-fuse --canonicalize --cse \
// RUN:   --linalg-fold-unit-extent-dims --canonicalize --graph-tile=tile=16 --canonicalize --cse | FileCheck %s --check-prefix=TILE

// A product and its element-wise tail: the tail is merged into one loop, not into the product, which reads each of its
// inputs' elements many times. Tiled, the tail is computed on each 16 x 16 tile of the product, whose sum goes in steps
// of 16 along k, in order.
// FUSE-LABEL: func.func @product_tail
// FUSE: linalg.generic
// FUSE-SAME: iterator_types = ["parallel", "parallel", "reduction"]
// FUSE: linalg.generic
// FUSE-SAME: iterator_types = ["parallel", "parallel"]
// FUSE: math.exp
// FUSE: return
// TILE-LABEL: func.func @product_tail
// TILE: scf.for %{{.*}} = %c0 to %c64 step %c16
// TILE-NEXT: scf.for %{{.*}} = %c0 to %c64 step %c16
// TILE: linalg.fill
// TILE-SAME: tensor<16x16xf32>
// TILE-NEXT: scf.for %{{.*}} = %c0 to %c64 step %c16
// TILE: linalg.generic
// TILE-SAME: iterator_types = ["parallel", "parallel", "reduction"]
// TILE-SAME: ins(%{{.*}}, %{{.*}} : tensor<16x16xf32>, tensor<16x16xf32>)
// TILE: linalg.generic
// TILE-SAME: iterator_types = ["parallel", "parallel"]
// TILE-SAME: ins(%{{.*}}, %{{.*}} : tensor<16x16xf32>, tensor<16xf32>)
// TILE: tensor.insert_slice
// TILE-SAME: tensor<16x16xf32> into tensor<64x64xf32>
func.func @product_tail(%a: tensor<64x64xf32>, %b: tensor<64x64xf32>, %bias: tensor<1x64xf32>) -> tensor<64x64xf32> {
    %p = graph.matmul %a, %b : tensor<64x64xf32>, tensor<64x64xf32>
    %bb = graph.broadcast %bias : tensor<1x64xf32> -> tensor<64x64xf32>
    %s = graph.add %p, %bb : tensor<64x64xf32>, tensor<64x64xf32>
    %y = graph.silu %s : tensor<64x64xf32>
    return %y : tensor<64x64xf32>
}

// -----

// silu(u) * v feeding a product: merged into the product it would be computed once for every column of the result, so it
// stays a loop of its own, tiled on its own, and the product reads its result
// FUSE-LABEL: func.func @gated
// FUSE: %[[H:.*]] = linalg.generic
// FUSE-SAME: iterator_types = ["parallel", "parallel"]
// FUSE: math.exp
// FUSE: linalg.generic
// FUSE-SAME: iterator_types = ["parallel", "parallel", "reduction"]
// FUSE-SAME: ins(%[[H]], %arg2
// TILE-LABEL: func.func @gated
// TILE: %[[H:.*]] = scf.for
// TILE: math.exp
// TILE: scf.for
// TILE: tensor.extract_slice %[[H]]
// TILE: linalg.generic
// TILE-SAME: iterator_types = ["parallel", "parallel", "reduction"]
func.func @gated(%u: tensor<64x64xf32>, %v: tensor<64x64xf32>, %w: tensor<64x64xf32>) -> tensor<64x64xf32> {
    %g = graph.silu %u : tensor<64x64xf32>
    %h = graph.mul %g, %v : tensor<64x64xf32>, tensor<64x64xf32>
    %m = graph.matmul %h, %w : tensor<64x64xf32>, tensor<64x64xf32>
    return %m : tensor<64x64xf32>
}

// -----

// rope reads its partner through a mod, which a tile could not read as one block: it is computed whole
// TILE-LABEL: func.func @rope
// TILE-NOT: scf.for
// TILE: linalg.generic
// TILE-SAME: ins(%arg0, %arg0, %arg1, %arg2 : tensor<3x64x4xf32>, tensor<3x64x4xf32>, tensor<64x4xf32>, tensor<64x4xf32>)
// TILE-NOT: scf.for
func.func @rope(%x: tensor<3x64x4xf32>, %cos: tensor<64x4xf32>, %sin: tensor<64x4xf32>) -> tensor<3x64x4xf32> {
    %r = graph.rope %x, %cos, %sin : tensor<3x64x4xf32>, tensor<64x4xf32>, tensor<64x4xf32>
    return %r : tensor<3x64x4xf32>
}
