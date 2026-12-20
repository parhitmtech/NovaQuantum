// RUN: nova-opt %s --nova-fuse | FileCheck %s
// Which element-wise ops become one nova.fused (docs/FUSION.md)

!t = !nova.tensor<f64>

// A chain, with an input used twice and a number: one group of one result
// CHECK-LABEL: func.func @chain
// CHECK-NEXT: %[[R:.*]] = nova.fused(%arg0, %arg2, %arg1) : (!nova.tensor<f64>, f64, !nova.tensor<f64>) -> !nova.tensor<f64> {
// CHECK-NEXT: ^bb0(%[[A:.*]]: !nova.tensor<f64>, %[[K:.*]]: f64, %[[B:.*]]: !nova.tensor<f64>):
// CHECK-NEXT: %[[S:.*]] = nova.scale %[[A]], %[[K]]
// CHECK-NEXT: %[[C:.*]] = nova.add %[[S]], %[[B]]
// CHECK-NEXT: %[[D:.*]] = nova.mul %[[C]], %[[A]]
// CHECK-NEXT: nova.yield %[[D]]
// CHECK-NEXT: }
// CHECK-NEXT: return %[[R]]
func.func @chain(%a: !t, %b: !t, %k: f64) -> !t {
  %0 = nova.scale %a, %k : !t
  %1 = nova.add %0, %b : !t
  %2 = nova.mul %1, %a : !t
  return %2 : !t
}

// One op is not a group
// CHECK-LABEL: func.func @one
// CHECK-NOT: nova.fused
func.func @one(%a: !t) -> !t {
  %0 = nova.relu %a : !t
  return %0 : !t
}

// %0 is needed outside the group, so it is made on its own
// CHECK-LABEL: func.func @used_twice
// CHECK: %[[A:.*]] = nova.sigmoid %arg0
// CHECK: nova.fused(%[[A]])
// CHECK: return %[[A]]
func.func @used_twice(%a: !t) -> (!t, !t) {
  %0 = nova.sigmoid %a : !t
  %1 = nova.relu %0 : !t
  %2 = nova.tanh %1 : !t
  return %0, %2 : !t, !t
}

// A write between: the scale must read %a before it
// CHECK-LABEL: func.func @written
// CHECK-NOT: nova.fused
func.func @written(%a: !t, %b: !t, %k: f64, %i: index) -> !t {
  %0 = nova.scale %a, %k : !t
  nova.set %k, %b[%i] : !t
  %1 = nova.relu %0 : !t
  return %1 : !t
}

// What a call does is not known
// CHECK-LABEL: func.func @called
// CHECK-NOT: nova.fused
func.func private @anything()
func.func @called(%a: !t) -> !t {
  %0 = nova.tanh %a : !t
  func.call @anything() : () -> ()
  %1 = nova.relu %0 : !t
  return %1 : !t
}

// A gradient added to between is no matter: no element-wise op reads gradients
// CHECK-LABEL: func.func @gradient
// CHECK: nova.accumulate_grad
// CHECK: nova.fused
func.func @gradient(%a: !t, %g: !t) -> !t {
  %0 = nova.relu_grad %g, %a : !t
  nova.accumulate_grad %a, %g : !t
  %1 = nova.tanh_grad %0, %a : !t
  return %1 : !t
}

// The loss's gradient is one number, so what makes it stays out
// CHECK-LABEL: func.func @loss
// CHECK: %[[G:.*]] = nova.scale %arg0
// CHECK: nova.fused(%[[G]], %arg1, %arg2)
func.func @loss(%g: !t, %p: !t, %y: !t, %k: f64) -> !t {
  %0 = nova.scale %g, %k : !t
  %1 = nova.mse_loss_grad %0, %p, %y : !t
  %2 = nova.sigmoid_grad %1, %p : !t
  return %2 : !t
}

// Reference counting has run: too late
// CHECK-LABEL: func.func @counted
// CHECK-NOT: nova.fused
func.func @counted(%a: !t) -> !t {
  %0 = nova.relu %a : !t
  %1 = nova.tanh %0 : !t
  nova.release %0 : !t
  return %1 : !t
}
