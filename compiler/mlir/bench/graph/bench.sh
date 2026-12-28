#!/bin/bash
# Times product.mlir and layer.mlir (gen_bench.py writes them) compiled four ways: one loop for each graph op, linalg's
# own element-wise fusion, --graph-fuse, and --graph-fuse with --graph-tile. Prints each one's seconds for three runs
# and its checksum's bits, which must be the same for all four.
#     bash bench.sh BUILD_DIR [TILE]    (BUILD_DIR: where bin/nova-opt is)
set -e
here=$(cd "$(dirname "$0")" && pwd)
B=$1/bin; TILE=${2:-32}
T=$(dirname "$(command -v mlir-opt || echo /usr/lib/llvm-20/bin/mlir-opt)"); L=$T/../lib
lower="--one-shot-bufferize=bufferize-function-boundaries function-boundary-type-conversion=identity-layout-map"
for prog in product layer; do
  for way in plain linalg fuse tile; do
    case $way in
      plain)  passes="";;
      linalg) passes="--linalg-fuse-elementwise-ops --canonicalize --cse";;
      fuse)   passes="--graph-fuse --canonicalize --cse";;
      tile)   passes="--graph-fuse --canonicalize --cse --linalg-fold-unit-extent-dims --canonicalize --graph-tile=tile=$TILE --canonicalize --cse";;
    esac
    $B/nova-opt "$here/$prog.mlir" --graph-decompose --convert-graph-to-linalg --canonicalize --cse $passes > /tmp/bench1.mlir
    $T/mlir-opt /tmp/bench1.mlir "$lower" --buffer-deallocation-pipeline --convert-linalg-to-loops --expand-strided-metadata \
      --lower-affine --convert-scf-to-cf --convert-math-to-llvm --convert-math-to-libm --convert-arith-to-llvm \
      --convert-cf-to-llvm --finalize-memref-to-llvm --convert-func-to-llvm --reconcile-unrealized-casts > /tmp/bench2.mlir
    times=""; bits=""
    for i in 1 2 3; do
      out=$($T/mlir-runner /tmp/bench2.mlir -O3 -e main -entry-point-result=void \
            -shared-libs=$L/libmlir_runner_utils.so,$L/libmlir_c_runner_utils.so)
      times="$times $(echo "$out" | sed -n 1p)"; bits=$(echo "$out" | tail -1)
    done
    printf "%-8s %-7s seconds:%s  checksum bits: %s\n" "$prog" "$way" "$times" "$bits"
  done
done
