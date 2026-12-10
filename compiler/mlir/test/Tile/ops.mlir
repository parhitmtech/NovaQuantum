// RUN: nova-opt %s --split-input-file --verify-diagnostics | FileCheck %s
//
// The tile dialect (docs/KERNELS.md): a kernel's ops on blocks, printed and parsed back; and its verifier's errors.

// CHECK-LABEL: func.func @add
// CHECK: tile.program_id 0
// CHECK: tile.arange 0 to 1024 : tensor<1024xi32>
// CHECK: tile.splat %{{.*}} : i32 -> tensor<1024xi32>
// CHECK: tile.load %arg0[%{{.*}}] mask %{{.*}} : !tile.ptr<f32>, tensor<1024xi32>, tensor<1024xi1> -> tensor<1024xf32>
// CHECK: tile.store %arg1[%{{.*}}], %{{.*}} : !tile.ptr<f32>, tensor<1024xi32>, tensor<1024xf32>
func.func @add(%x: !tile.ptr<f32>, %out: !tile.ptr<f32>, %n: i32) attributes {tile.kernel} {
  %pid = tile.program_id 0
  %r = tile.arange 0 to 1024 : tensor<1024xi32>
  %s = tile.splat %pid : i32 -> tensor<1024xi32>
  %o = arith.addi %s, %r : tensor<1024xi32>
  %ns = tile.splat %n : i32 -> tensor<1024xi32>
  %m = arith.cmpi slt, %o, %ns : tensor<1024xi32>
  %v = tile.load %x[%o] mask %m : !tile.ptr<f32>, tensor<1024xi32>, tensor<1024xi1> -> tensor<1024xf32>
  tile.store %out[%o], %v : !tile.ptr<f32>, tensor<1024xi32>, tensor<1024xf32>
  return
}

// -----

func.func @not_power_of_two() {
  // expected-error @+1 {{is 1000 ints long: a block's size is a power of two}}
  %r = tile.arange 0 to 1000 : tensor<1000xi32>
  return
}

// -----

func.func @wrong_length() {
  // expected-error @+1 {{gives 16 ints, so its type is tensor<16xi32>}}
  %r = tile.arange 0 to 16 : tensor<8xi32>
  return
}

// -----

func.func @shapes(%x: !tile.ptr<f32>, %o: tensor<16xi32>, %m: tensor<8xi1>) {
  // expected-error @+1 {{has offsets and mask of different shapes}}
  %v = tile.load %x[%o] mask %m : !tile.ptr<f32>, tensor<16xi32>, tensor<8xi1> -> tensor<16xf32>
  return
}

// -----

func.func @element(%x: !tile.ptr<f32>, %o: tensor<16xi32>, %v: tensor<16xi32>) {
  // expected-error @+1 {{stores 'f32' elements through its pointer}}
  tile.store %x[%o], %v : !tile.ptr<f32>, tensor<16xi32>, tensor<16xi32>
  return
}
