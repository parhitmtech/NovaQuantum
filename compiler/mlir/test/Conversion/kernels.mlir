// RUN: nova-opt %s --nova-outline-kernels | FileCheck %s --check-prefixes=CHECK,CPU
// RUN: nova-opt %s --nova-outline-kernels=arch=sm_80 | FileCheck %s --check-prefixes=CHECK,GPU
// A nova.fused as a kernel and the calls that launch it (docs/FUSION.md)

!t = !nova.tensor<f64>

// CHECK-LABEL: func.func @f
// CHECK: %[[S:.*]] = call @nova_kernel_shape(%{{.*}}, %{{.*}}, %arg0, %arg1)
// CHECK: call @nova_kernel_tensor(%arg0)
// CHECK: call @nova_kernel_tensor(%arg1)
// CHECK: call @nova_kernel_number(%arg2)
// CPU: llvm.mlir.zero : !llvm.ptr
// GPU: llvm.mlir.addressof @nova_kernels_ptx
// CHECK: %[[HOST:.*]] = constant @nova_kernel_0
// CHECK: %[[R:.*]] = call @nova_kernel_run(%{{.*}}, %[[S]], %[[HOST]]
// CHECK: return %[[R]]
func.func @f(%a: !t, %b: !t, %k: f64) -> !t {
  %0 = nova.fused(%a, %k, %b) : (!t, f64, !t) -> !t {
  ^bb0(%x: !t, %s: f64, %y: !t):
    %1 = nova.scale %x, %s : !t
    %2 = nova.add %1, %y : !t
    nova.yield %2 : !t
  }
  return %0 : !t
}

// Each thread's elements: from its own number on, as many apart as there are threads
// GPU: gpu.module @nova_kernels [#nvvm.target<O = 3, chip = "sm_80">]
// GPU: gpu.func @nova_kernel_0(%[[N:.*]]: i64, %[[COLS:.*]]: i64, %{{.*}}: !llvm.ptr, %{{.*}}: !llvm.ptr, %{{.*}}: i64, %{{.*}}: !llvm.ptr, %{{.*}}: i64, %{{.*}}: f64) kernel
// GPU: gpu.block_id x
// GPU: scf.for %{{.*}} = %{{.*}} to %[[N]] step

// Inputs of the result's size: one loop with no columns. Else: each element's column, for the inputs that are rows.
// CHECK-LABEL: func.func private @nova_kernel_0(%arg0: i64, %arg1: i64, %arg2: !llvm.ptr)
// CHECK: scf.if
// CHECK-NOT: arith.remui
// CHECK: scf.for %{{.*}} = %arg0 to %arg1
// CHECK: arith.mulf
// CHECK-NEXT: llvm.getelementptr
// CHECK: arith.addf
// CHECK: llvm.store
// CHECK: else
// CHECK: arith.remui
// CHECK: arith.select
