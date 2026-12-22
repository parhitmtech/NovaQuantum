// A step's arithmetic as a graph, on Nova's runtime (docs/GRAPH_IR.md): every bit the same program in nova ops gives, as it
// is, fused and in the JIT, with nothing left unfreed
// RUN: nova-compile %s -o %t && env NOVA_MEMORY=1 %t 2> %t.memory | FileCheck %s
// RUN: FileCheck %s --check-prefix=MEMORY < %t.memory
// RUN: nova-compile %s --fuse -o %t.fused && env NOVA_MEMORY=1 %t.fused 2> %t.memory | FileCheck %s
// RUN: FileCheck %s --check-prefix=MEMORY < %t.memory
// RUN: nova-compile %s --run | FileCheck %s
func.func @fill(%t: !nova.tensor<f64>, %rows: index, %cols: index, %from: f64) {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %step = arith.constant 0.3719 : f64
    %one = arith.constant 1.0 : f64
    scf.for %i = %c0 to %rows step %c1 {
        scf.for %j = %c0 to %cols step %c1 {
            %n = arith.muli %i, %cols : index
            %m = arith.addi %n, %j : index
            %k = arith.index_cast %m : index to i64
            %f = arith.sitofp %k : i64 to f64
            %g = arith.mulf %f, %step : f64
            %r = arith.remf %g, %one : f64
            %h = arith.subf %r, %from : f64
            nova.set %h, %t[%i, %j] : !nova.tensor<f64>
        }
    }
    return
}

// How many elements of two tensors differ in any bit
func.func @differ(%a: !nova.tensor<f64>, %b: !nova.tensor<f64>, %rows: index, %cols: index) -> i32 {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %none = arith.constant 0 : i32
    %n = scf.for %i = %c0 to %rows step %c1 iter_args(%s = %none) -> i32 {
        %m = scf.for %j = %c0 to %cols step %c1 iter_args(%r = %s) -> i32 {
            %x = nova.get %a[%i, %j] : !nova.tensor<f64>
            %y = nova.get %b[%i, %j] : !nova.tensor<f64>
            %p = arith.bitcast %x : f64 to i64
            %q = arith.bitcast %y : f64 to i64
            %d = arith.cmpi ne, %p, %q : i64
            %e = arith.extui %d : i1 to i32
            %t = arith.addi %r, %e : i32
            scf.yield %t : i32
        }
        scf.yield %m : i32
    }
    return %n : i32
}

func.func @graph(%tx: !nova.tensor<f64>, %tw: !nova.tensor<f64>, %ty: !nova.tensor<f64>) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    %k = arith.constant 0.1 : f64
    %one = arith.constant 1.0 : f64
    %x = graph.import %tx : !nova.tensor<f64> -> tensor<?x?xf64>
    %w = graph.import %tw : !nova.tensor<f64> -> tensor<?x?xf64>
    %y = graph.import %ty : !nova.tensor<f64> -> tensor<?x?xf64>
    %p = graph.matmul %x, %w : tensor<?x?xf64>, tensor<?x?xf64>
    %p2 = graph.matmul %x, %w : tensor<?x?xf64>, tensor<?x?xf64>
    %row = graph.sum_rows %p2 : tensor<?x?xf64>
    %rows = graph.broadcast_rows %row, %p : tensor<1x?xf64>, tensor<?x?xf64>
    %s = graph.add %rows, %p : tensor<?x?xf64>, tensor<?x?xf64>
    %g = graph.sigmoid %s : tensor<?x?xf64>
    %rows2 = graph.broadcast_rows %row, %g : tensor<1x?xf64>, tensor<?x?xf64>
    %d = graph.sub %g, %rows2 : tensor<?x?xf64>, tensor<?x?xf64>
    %h = graph.mul_scalar %d, %k : tensor<?x?xf64>
    %b = graph.broadcast_rows %row, %h : tensor<1x?xf64>, tensor<?x?xf64>
    %m = graph.mul %h, %b : tensor<?x?xf64>, tensor<?x?xf64>
    %l = graph.mse_loss %m, %y : tensor<?x?xf64>, tensor<?x?xf64>
    %o = graph.ones : tensor<5x2xf64>
    %q = graph.div %h, %o : tensor<?x?xf64>, tensor<5x2xf64>
    %r = graph.relu %q : tensor<5x2xf64>
    %r2 = graph.relu %r : tensor<5x2xf64>
    %r3 = graph.mul_scalar %r2, %one : tensor<5x2xf64>
    %e = graph.transpose %r3 : tensor<5x2xf64>
    %te = graph.export %e : tensor<2x5xf64> -> !nova.tensor<f64>
    %tl = graph.export %l : tensor<1x1xf64> -> !nova.tensor<f64>
    return %te, %tl : !nova.tensor<f64>, !nova.tensor<f64>
}

// The same in nova ops
func.func @plain(%x: !nova.tensor<f64>, %w: !nova.tensor<f64>, %y: !nova.tensor<f64>) -> (!nova.tensor<f64>, !nova.tensor<f64>) {
    %k = arith.constant 0.1 : f64
    %p = nova.matmul %x, %w : !nova.tensor<f64>
    %row = nova.sum_rows %p : !nova.tensor<f64>
    %s = nova.add %p, %row : !nova.tensor<f64>
    %g = nova.sigmoid %s : !nova.tensor<f64>
    %d = nova.sub %g, %row : !nova.tensor<f64>
    %h = nova.scale %d, %k : !nova.tensor<f64>
    %b = nova.broadcast_rows %row, %h : !nova.tensor<f64>
    %m = nova.mul %h, %b : !nova.tensor<f64>
    %l = nova.mse_loss %m, %y : !nova.tensor<f64>
    %o = nova.ones_like %h : !nova.tensor<f64>
    %q = nova.div %h, %o : !nova.tensor<f64>
    %r = nova.relu %q : !nova.tensor<f64>
    %e = nova.transpose %r : !nova.tensor<f64>
    return %e, %l : !nova.tensor<f64>, !nova.tensor<f64>
}

func.func @main() {
    %c1 = arith.constant 1 : index
    %c2 = arith.constant 2 : index
    %c3 = arith.constant 3 : index
    %c5 = arith.constant 5 : index
    %half = arith.constant 0.5 : f64
    %x = nova.zeros %c5, %c3 : !nova.tensor<f64>
    %w = nova.zeros %c3, %c2 : !nova.tensor<f64>
    %y = nova.zeros %c5, %c2 : !nova.tensor<f64>
    call @fill(%x, %c5, %c3, %half) : (!nova.tensor<f64>, index, index, f64) -> ()
    call @fill(%w, %c3, %c2, %half) : (!nova.tensor<f64>, index, index, f64) -> ()
    call @fill(%y, %c5, %c2, %half) : (!nova.tensor<f64>, index, index, f64) -> ()
    %e, %l = call @graph(%x, %w, %y) : (!nova.tensor<f64>, !nova.tensor<f64>, !nova.tensor<f64>) -> (!nova.tensor<f64>, !nova.tensor<f64>)
    %e2, %l2 = call @plain(%x, %w, %y) : (!nova.tensor<f64>, !nova.tensor<f64>, !nova.tensor<f64>) -> (!nova.tensor<f64>, !nova.tensor<f64>)
    nova.print %e : !nova.tensor<f64>
    %d = call @differ(%e, %e2, %c2, %c5) : (!nova.tensor<f64>, !nova.tensor<f64>, index, index) -> i32
    %d2 = call @differ(%l, %l2, %c1, %c1) : (!nova.tensor<f64>, !nova.tensor<f64>, index, index) -> i32
    // CHECK: 0.0468
    // CHECK-NEXT: {{^}}0{{$}}
    nova.print %d : i32
    // CHECK-NEXT: {{^}}0{{$}}
    nova.print %d2 : i32
    // MEMORY: 0 never freed
    return
}
