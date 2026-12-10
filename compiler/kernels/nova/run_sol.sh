#!/bin/bash
# The Nova kernels on SOL: compile each to Triton IR here, then run it on a GPU node (docs/KERNELS.md).
#   bash run_sol.sh [PYTHON]     PYTHON: a Python with PyTorch, which brings Triton (as ../triton/run_triton.sh)
#SBATCH -p public
#SBATCH -G a100:1
#SBATCH -t 0-00:20
#SBATCH -o nova-kernels-%j.out
set -e
cd "$(dirname "$0")"
PY=${1:-python}
NOVA_COMPILE=${NOVA_COMPILE:-../../../build/mlir/bin/nova-compile}
$NOVA_COMPILE ../../../examples/kernels/add.nova --emit=ttir -o add.ttir
$PY compile_ttir.py add.ttir
$PY run_kernel.py add.ttir add
