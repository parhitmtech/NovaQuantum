#!/bin/bash
# Training on a SOL node's GPUs (docs/DISTRIBUTED.md, G1): from this directory, `sbatch run_train_sol.sh`. The programs
# in asm/ (gen.sh) are Nova's, compiled as one rank or split by the compiler; here they are linked with the GPU runtime.
#   1. check: the test programs give the CPU's output, digit for digit, at every way of splitting them;
#      with the kernels the compiler wrote (-fused) too;
#   2. fusion: chain.nova, element-wise work only, with a kernel an operation and with one for all;
#   3. speed: mlp.nova's time a step on one CPU core, then 1, 2 and 4 GPUs, and the same losses from all of them.
# The output lands in nova-train-<job id>.out here.
#SBATCH --job-name=nova-train
#SBATCH --partition=public
#SBATCH --qos=public
#SBATCH --nodes=1
#SBATCH --gres=gpu:a100:4
#SBATCH --cpus-per-task=12
#SBATCH --mem=64G
#SBATCH --time=0-00:30:00
#SBATCH --output=nova-train-%j.out
set -e
cd "${SLURM_SUBMIT_DIR:-.}"
module load "${CUDA_MODULE:-cuda-12.6.1-gcc-12.1.0}" 2>/dev/null || module load cuda 2>/dev/null || true
command -v nvcc >/dev/null || { echo "no nvcc: set CUDA_MODULE to one of \`module avail cuda\`"; exit 1; }
nvidia-smi --query-gpu=index,name,memory.total --format=csv,noheader
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
cp -r ../.. "$W/runtime"; G=$W/runtime/gpu
ARCH=${ARCH:-sm_80}

echo; echo "== Building the runtimes"
(cd "$W" && for f in nova_runtime nova_ranks nova_device nova_quantum; do gcc -O2 -c "runtime/$f.c" -o "$f.o"; done
 gcc -O2 -c runtime/gpu/dist/ring.c -o ring.o && ar rcs cpu.a ./*.o)
for exact in 1 ""; do
    make -s -C "$G" clean >/dev/null; make -s -C "$G" ARCH="$ARCH" EXACT=$exact libnova_runtime_gpu.a
    cp "$G/libnova_runtime_gpu.a" "$W/gpu${exact:+-exact}.a"
done
link() { nvcc -arch="$ARCH" "asm/$1.s" "$W/$2.a" -lstdc++ -lpthread -lm -o "$W/$1-$2"; }

echo; echo "== The same numbers as the CPU"
status=0
for p in check-one check-data check-zero0 check-zero1 check-zero2 check-zero3 check-tensor-one check-tensor; do
    link $p cpu; link $p gpu-exact
    "$W/$p-cpu" > "$W/a" 2>/dev/null
    if "$W/$p-gpu-exact" > "$W/b" 2> "$W/err" && cmp -s "$W/a" "$W/b"; then echo "$p: the same"
    else echo "$p: DIFFERENT"; tail -3 "$W/err"; diff "$W/a" "$W/b" | head -6; status=1; fi
done
# The compiler's kernels, against the program without them on the CPU
for p in check-fuse check-one check-data check-zero3 check-tensor; do
    link $p cpu; link $p-fused gpu-exact
    "$W/$p-cpu" > "$W/a" 2>/dev/null
    if "$W/$p-fused-gpu-exact" > "$W/b" 2> "$W/err" && cmp -s "$W/a" "$W/b"; then echo "$p-fused: the same"
    else echo "$p-fused: DIFFERENT"; tail -3 "$W/err"; diff "$W/a" "$W/b" | head -6; status=1; fi
done

# A program's lines with the time each came, and then the median time between two steps' losses
timed() {  # name, program, seconds at most
    timeout "$3" stdbuf -oL "$2" 2> "$W/err" | while IFS= read -r line; do echo "$(date +%s%N) $line"; done > "$W/$1.times" || true
    grep -h ' step ' "$W/$1.times" | awk 'p {print ($1 - p) / 1e6} {p = $1}' | tail -n +3 | sort -g > "$W/gaps"
    cut -d' ' -f2- "$W/$1.times" > "$W/$1.out"
    [ -s "$W/gaps" ] || { echo "$1: no steps"; tail -3 "$W/err"; status=1; return; }
    awk -v n="$1" '{t[NR] = $1} END {printf "%-15s %10.2f ms a step (median of %d)\n", n, t[int((NR + 1) / 2)], NR}' "$W/gaps"
}
echo; echo "== chain.nova: ten element-wise operations a step on 4096 x 4096 doubles"
for p in chain chain-fused; do
    link $p gpu; timed $p "$W/$p-gpu" 120
    NOVA_MEMORY=1 "$W/$p-gpu" 2>&1 >/dev/null | grep -o 'peak [0-9]* bytes' || true
done
cmp -s "$W/chain.out" "$W/chain-fused.out" && echo "the same numbers" || { echo "OTHER numbers"; status=1; }

echo; echo "== mlp.nova: 1024 -> 1536 -> 64, 2048 examples, Adam, in double precision"
link mlp-1 cpu; timed "one CPU core" "$W/mlp-1-cpu" 90
for p in mlp-1 mlp-1-fused mlp-data-2 mlp-data-4 mlp-zero3-4 mlp-tensor-2 mlp-tensor-4; do link $p gpu; timed $p "$W/$p-gpu" 120; done
echo
for p in "one CPU core" mlp-1-fused mlp-data-2 mlp-data-4 mlp-zero3-4 mlp-tensor-2 mlp-tensor-4; do
    # the lines both printed: a run stopped by its time limit has fewer
    n=$(cat "$W/mlp-1.out" | wc -l); m=$(cat "$W/$p.out" | wc -l); [ "$m" -lt "$n" ] && n=$m
    if [ "$n" -gt 0 ] && cmp -s <(head -n "$n" "$W/mlp-1.out") <(head -n "$n" "$W/$p.out"); then
        echo "$p: one GPU's numbers, $(head -n "$n" "$W/$p.out" | grep -c step) steps"
    else
        echo "$p: OTHER numbers than one GPU"; status=1
        diff <(head -n "$n" "$W/mlp-1.out") <(head -n "$n" "$W/$p.out") | head -4
    fi
done
echo; tail -2 "$W/mlp-1.out"
exit $status
