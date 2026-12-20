// RUN: nova-opt %s | nova-opt | FileCheck %s
// RUN: nova-opt %s --nova-free-tensors | FileCheck %s --check-prefix=FREE
// RUN: nova-opt %s --nova-free-tensors --nova-memory-report 2>&1 >/dev/null | FileCheck %s --check-prefix=MEMORY
// nova.fused (docs/FUSION.md): only its result is a tensor of the program

!t = !nova.tensor<f64>

// CHECK: nova.fused(%{{.*}}, %{{.*}}) : (!nova.tensor<f64>, f64) -> !nova.tensor<f64> {
// CHECK: nova.yield
// FREE: nova.yield
// FREE-NEXT: }
// FREE-NEXT: nova.release
// FREE: nova.release
// FREE-NOT: nova.release
// MEMORY: 2 tensors allocated
// MEMORY: nova.ones: 48 bytes
// MEMORY: nova.fused: 48 bytes
// MEMORY: peak: 96 bytes
func.func @main() {
  %r = arith.constant 2 : index
  %c = arith.constant 3 : index
  %k = arith.constant 2.0 : f64
  %a = nova.ones %r, %c : !t
  %b = nova.fused(%a, %k) : (!t, f64) -> !t {
  ^bb0(%x: !t, %s: f64):
    %0 = nova.scale %x, %s : !t
    %1 = nova.relu %0 : !t
    nova.yield %1 : !t
  }
  nova.print %b : !t
  return
}
