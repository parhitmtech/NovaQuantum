#!/bin/bash
# NovaLM's forward pass on a SOL GPU with Nova's kernels (docs/KERNELS.md, L7): each kernel of llama.nova compiled to
# Triton IR here and to a cubin by Triton, then `novalm gpu-check`: every step's logits and next token against
# NovaLM's CPU forward pass, and both one's tokens per second.
#   sbatch run_llama_sol.sh MODEL.nvw [PYTHON]      MODEL: a NovaLM weights file (novalm convert, or novalm tiny)
#SBATCH -p public
#SBATCH -G a100:1
#SBATCH -t 0-00:30
#SBATCH -o nova-llama-%j.out
set -e
cd "$(dirname "$0")"
MODEL=${1:?a NovaLM weights file}
PY=${2:-python}
NOVA_COMPILE=${NOVA_COMPILE:-../../../build/mlir/bin/nova-compile}
NOVALM=${NOVALM:-../../third_party/NovaLM/target/release/novalm}
[ -x "$NOVALM" ] || cargo build --release --manifest-path ../../third_party/NovaLM/Cargo.toml --bin novalm
mkdir -p llama-cubins
for k in embed rmsnorm matvec rope kv_store attend swiglu residual; do
    $NOVA_COMPILE ../../../examples/kernels/llama.nova --emit=ttir --kernel=$k -o llama-cubins/$k.ttir
    $PY compile_ttir.py llama-cubins/$k.ttir --out llama-cubins
done
$NOVALM gpu-check "$MODEL" llama-cubins
