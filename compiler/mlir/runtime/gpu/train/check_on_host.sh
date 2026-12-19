#!/bin/bash
# The GPU's tensor operations (nova_tensor_gpu.cu) and the ranks that use them, checked without a GPU: built for the host
# (cuda_on_host.h), under sanitizers, every test program must print what the CPU's runtime prints, and need the same
# memory. CI runs it; run_train_sol.sh does the same on GPUs.
set -e
cd "$(dirname "$0")/../.."
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
CC=${CC:-clang-20} CXX=${CXX:-clang++-20}  # GCC's ThreadSanitizer does not start on recent kernels
build() {  # directory, flags
    mkdir "$W/$1"
    for f in nova_runtime nova_ranks nova_quantum nova_device gpu/dist/ring; do
        [ "$f" = nova_device ] && [ "$1" != cpu ] && continue  # nova_tensor_gpu.cu takes its place
        $CC -O1 -g -Wall -Wextra "${@:2}" -I. -c "$f.c" -o "$W/$1/$(basename "$f").o"
    done
}
build cpu
for sanitize in address,undefined thread; do
    d=gpu-${sanitize%%,*}
    build $d -fsanitize=$sanitize -fno-sanitize-recover=all -DNOVA_TENSOR_GPU
    $CXX -O1 -g -std=c++17 -Wall -Wextra -fsanitize=$sanitize -fno-sanitize-recover=all -x c++ -c gpu/nova_tensor_gpu.cu \
        -o "$W/$d/tensor.o"
done
export ASAN_OPTIONS=detect_leaks=0 TSAN_OPTIONS=halt_on_error=1 NOVA_MEMORY=1  # freed tensors are kept, not leaked
for s in gpu/train/asm/check-*.s; do
    p=$(basename "$s" .s)
    $CC "$s" "$W"/cpu/*.o -lpthread -lm -o "$W/a"; "$W/a" > "$W/want" 2> "$W/want-memory"
    for sanitize in address,undefined thread; do
        $CXX -fsanitize=$sanitize "$s" "$W/gpu-${sanitize%%,*}"/*.o -lpthread -lm -o "$W/b"
        for fake in 4 2; do  # a GPU for each rank, and ranks sharing them
            NOVA_FAKE_GPUS=$fake "$W/b" > "$W/got" 2> "$W/got-memory" || { tail -20 "$W/got-memory"; exit 1; }
            diff "$W/want" "$W/got"; diff "$W/want-memory" "$W/got-memory"
        done
    done
    echo "$p: the CPU's numbers and memory, $(sed 's/.*peak //; s/,.*//' "$W/want-memory")"
done
