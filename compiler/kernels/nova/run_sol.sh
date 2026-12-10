#!/bin/bash
# The Nova kernels on SOL: compile each to Triton IR here, then run it on a GPU node (docs/KERNELS.md).
#   bash run_sol.sh [PYTHON]     PYTHON: a Python with PyTorch, which brings Triton (as ../triton/run_triton.sh)
#SBATCH -p public
#SBATCH -G a100:1
#SBATCH -t 0-00:30
#SBATCH -o nova-kernels-%j.out
set -e
cd "$(dirname "$0")"
PY=${1:-python}
NOVA_COMPILE=${NOVA_COMPILE:-../../../build/mlir/bin/nova-compile}
$NOVA_COMPILE ../../../examples/kernels/add.nova --emit=ttir -o add.ttir
$PY compile_ttir.py add.ttir
$PY run_kernel.py add.ttir add
for k in matmul matmul_tf32; do
    $NOVA_COMPILE ../../../examples/kernels/matmul.nova --emit=ttir --kernel=$k -o $k.ttir
    $PY compile_ttir.py $k.ttir
    $PY run_kernel.py $k.ttir $k
done
$NOVA_COMPILE ../../../examples/kernels/decode.nova --emit=ttir -o decode.ttir
$PY compile_ttir.py decode.ttir
$PY run_kernel.py decode.ttir decode
for k in attention attention_tf32; do
    $NOVA_COMPILE ../../../examples/kernels/attention.nova --emit=ttir --kernel=$k -o $k.ttir
    $PY compile_ttir.py $k.ttir
    $PY run_kernel.py $k.ttir $k
done
