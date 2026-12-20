#!/bin/bash
# Compiles the programs run_train_sol.sh runs to x86-64 assembly, so a SOL node needs no Nova compiler: one file a program
# and a way of running it. Run after changing one of them or the compiler.
#   NOVA_COMPILE=path/to/nova-compile CLANG=clang-20 bash gen.sh
set -e
cd "$(dirname "$0")"
NOVA_COMPILE=${NOVA_COMPILE:-../../../../build/mlir/bin/nova-compile}
CLANG=${CLANG:-clang-20}
RUN=../../../test/Run
one() {  # name, program, options
    "$NOVA_COMPILE" "$2" "${@:3}" --emit=llvm-ir 2> one.err > one.ll || { cat one.err >&2; exit 1; }
    # -fno-addrsig: GNU's assembler does not know LLVM's .addrsig
    "$CLANG" -O2 -fPIC -fno-addrsig -fno-ident -Wno-override-module -S one.ll -o "$1.s"
    rm one.ll one.err
}
mkdir -p asm
one asm/check-one $RUN/zero.nova
one asm/check-data $RUN/data-parallel.nova --data-parallel=4
for z in 0 1 2 3; do one asm/check-zero$z $RUN/zero.nova --data-parallel=4 --zero=$z; done
one asm/check-tensor-one $RUN/tensor-parallel.nova
one asm/check-tensor $RUN/tensor-parallel.nova --tensor-parallel=4
one asm/mlp-1 mlp.nova
for n in 2 4; do
    one asm/mlp-data-$n mlp.nova --data-parallel=$n
    one asm/mlp-tensor-$n mlp.nova --tensor-parallel=$n
done
one asm/mlp-zero3-4 mlp.nova --data-parallel=4 --zero=3
# The same with the compiler's own kernels (docs/FUSION.md): this needs CUDA's libdevice here, not on the node
for p in one data zero3 tensor; do
    case $p in
        one) set -- $RUN/zero.nova ;;
        data) set -- $RUN/data-parallel.nova --data-parallel=4 ;;
        zero3) set -- $RUN/zero.nova --data-parallel=4 --zero=3 ;;
        tensor) set -- $RUN/tensor-parallel.nova --tensor-parallel=4 ;;
    esac
    one asm/check-$p-fused "$@" --fuse --gpu
done
one asm/check-fuse $RUN/fuse.nova
one asm/check-fuse-fused $RUN/fuse.nova --fuse --gpu
one asm/chain chain.nova
one asm/chain-fused chain.nova --fuse --gpu
one asm/mlp-1-fused mlp.nova --fuse --gpu
