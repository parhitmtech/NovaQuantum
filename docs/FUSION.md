# Fusion: kernels the compiler writes

`nova-compile --fuse` finds chains of element-wise operations in a program and runs each chain as one kernel, which the
compiler writes: a loop for the CPU and, with `--gpu`, PTX for an NVIDIA GPU. This is G2 of the [roadmap](ROADMAP.md),
after G1 ([DISTRIBUTED.md](DISTRIBUTED.md)), where each tensor operation has a kernel written by hand.

```
nova-compile prog.nova --fuse -o prog                              kernels for the CPU
nova-compile prog.nova --fuse --gpu --gpu-arch=sm_80 -o prog       and for a GPU (sm_80: A100, sm_90: H100)
```

## Why

`relu(x * 3.0 + y)` is three operations. Run one at a time, each reads its inputs from memory and writes a whole tensor, and
two of those tensors are read once and thrown away. Such work is limited by memory, not by arithmetic, so most of the time
goes to moving numbers nobody asked for. One kernel loads an element of `x` and `y`, does the three steps in registers, and
stores one number.

## How it works

**1. Grouping** (`--nova-fuse`, `lib/Conversion/Fuse.cpp`). A group grows backward from its last operation. The operation
that makes an operand joins if it is element-wise, if everything that uses its result is in the group, and if nothing
between it and the end of the group writes a tensor. The group becomes one `nova.fused` op, at the place of its last
operation, with the original operations inside:

```mlir
%r = nova.fused(%x, %k, %y) : (!nova.tensor<f64>, f64, !nova.tensor<f64>) -> !nova.tensor<f64> {
^bb0(%a: !nova.tensor<f64>, %s: f64, %b: !nova.tensor<f64>):
  %0 = nova.scale %a, %s : !nova.tensor<f64>
  %1 = nova.add %0, %b : !nova.tensor<f64>
  %2 = nova.relu %1 : !nova.tensor<f64>
  nova.yield %2 : !nova.tensor<f64>
}
```

Keeping the operations inside means that the memory analysis still works out shapes from them, and that an error still names
the line of the operation that failed. The tensors that are no longer made are not counted: the predicted peak falls with the
real one, so a program can fit a `--memory-budget` it did not fit before.

**2. Writing the kernel** (`--nova-outline-kernels`, `lib/Conversion/Kernels.cpp`). One piece of code turns the group into
arithmetic on single numbers, and it is used twice: inside a loop for the CPU, and inside a `gpu.func` in which each thread
takes every so many elements. Operations are written with the runtime's formulas in the runtime's order, so the result is the
same to the last bit. Whether an input has the result's shape or is a row repeated over it is known only when the program
runs, so a kernel has a loop for each case, and the usual one does no division to find an element's column.

**3. PTX.** MLIR's own passes take the `gpu.func` through the `nvvm` dialect to LLVM and its NVPTX backend. The PTX is put in
the program as a string (`--nova-embed-kernels`). `exp` and `tanh` on a GPU come from CUDA's `libdevice`, found through
`CUDA_HOME` when the program is compiled. Without it, `sigmoid` and `tanh` stay the runtime's kernels and the rest is fused.

**4. Running it.** In place of the group the program asks the runtime to check the shapes (`nova_kernel_shape`, with each
operation's own line), hands it the inputs, and calls `nova_kernel_run`, which allocates the result and launches the kernel.
A compiled program carries both versions, so one file links with the CPU's runtime or the GPU's. The GPU's gives the PTX to
CUDA's driver, which compiles it for its GPU the first time it is needed.

## Results

`runtime/gpu/train/chain.nova` does element-wise work only, about ten operations a step on 4096 x 4096 tensors of doubles. On
one core of a laptop (Core Ultra 7 155H), the median of three runs:

| | One operation at a time | Fused |
|---|---|---|
| Time, 30 steps | 54.9 s | 19.9 s (2.8x faster) |
| Peak memory | 671 MB | 403 MB (40% less) |

The output is the same. **The GPU's kernels have not run on a GPU yet.** NVIDIA's assembler accepts them for the A100 and the
H100, and programs link with the GPU runtime; `runtime/gpu/train/run_train_sol.sh` is the run that will check their numbers
and time them.

## Checks

- Every test program gives the same output fused, to the last bit, with one rank and with data parallelism, ZeRO's stages 0 to
  3 and tensor parallelism on 2 and 4.
- `test/Conversion/fuse.mlir` has what must not be fused: a value needed elsewhere, a write or a call in between.
- In CI, fused programs run with the GPU runtime's bookkeeping on the host, under ASan, UBSan and ThreadSanitizer.

## Limits

- **Element-wise operations only.** Matrix products, sums and losses are still the runtime's kernels, so a network whose time
  goes to matrix products gains little.
- **One result a group.** A value needed outside a group is not fused into it.
- **A bias added to a matrix stops a chain in the backward pass.** Its gradient goes through `nova.sum_to`, which may be a
  sum over rows, and only the shapes at run time tell.
- **Doubles only**, as everywhere in Nova's tensors.
- **The order of errors.** In a program with two shape errors, fusion can report the later one first, since a group's shapes
  are checked at its end.
- `--fuse` is off unless asked for.
