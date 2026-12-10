#!/bin/bash
# Nova's kernels on a SOL GPU (docs/KERNELS.md, D1-D4): each one's Triton IR (ttir/, written by gen_ttir.sh) compiled
# by Triton, launched on PyTorch tensors, checked against PyTorch and timed against cuBLAS and PyTorch. From this
# directory on SOL: `sbatch run_sol.sh`. The output lands in nova-kernels-<job id>.out here.
#SBATCH --job-name=nova-kernels
#SBATCH --partition=public
#SBATCH --qos=public
#SBATCH --gres=gpu:a100:1
#SBATCH --time=0-00:30:00
#SBATCH --output=nova-kernels-%j.out
set -e
cd "${SLURM_SUBMIT_DIR:-.}"
source ./python_env.sh
"$PYTHON" run_kernel.py ttir/add.ttir add
for k in matmul matmul_tf32 attention attention_tf32 decode; do
    "$PYTHON" compile_ttir.py ttir/$k.ttir
    "$PYTHON" run_kernel.py ttir/$k.ttir $k
done
