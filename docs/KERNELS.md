# GPU kernels in Nova

Nova's `@kernel` functions are GPU kernels written on blocks of values, as Triton's are. They are lowered through
Nova's own MLIR pipeline to Triton IR, and Triton's compiler takes them from there to PTX. This is step D of
[ROADMAP.md](ROADMAP.md). It joins the two tracks the project had kept apart: the compiler (front end, `nova`
dialect, lowering) and the GPU kernels (`compiler/kernels/`, CUDA and Triton matmuls measured against cuBLAS).

Status: D1 built (vector kernels: program ids, ranges, masked loads and stores, elementwise arithmetic). Next are
D2 (`dot`, 2D blocks, loops: matmul), D3 (FlashAttention's forward pass), D4 (paged decode attention over NovaLM's
KV blocks), then NovaLM on the GPU.

## 1. A kernel

```
@kernel
def add(Tensor x, Tensor y, Tensor out, int n):
    int pid = tile.program_id(0)
    Block<int> offsets = pid * 1024 + tile.arange(0, 1024)
    Block<bool> inside = offsets < n
    Block<float> a = tile.load(x, offsets, inside)
    Block<float> b = tile.load(y, offsets, inside)
    tile.store(out, offsets, a + b, inside)
```

A launch runs the kernel once per *program* on a grid; `tile.program_id(0)` is this one's index. A `Block<T>` holds
one value per lane, and its size is fixed when the kernel is compiled (`tile.arange(0, 1024)`, a power of two, as
Triton's must be). Arithmetic and comparisons apply lane by lane, and a scalar meeting a block is the same in every
lane. `tile.load(x, offsets, mask)` reads the elements of a Tensor parameter at a block of offsets, giving 0 where
the mask is false; `tile.store` writes them. That is Triton's programming model: blocks, not threads, with the
compiler deciding how a block is spread over a program's threads (its layouts).

The check pass knows kernels:
- a kernel takes Tensor, int and float parameters and returns nothing;
- `tile.*` exists only inside kernels;
- block arithmetic needs numbers of one kind (`Block<int> + Block<float>` is an error that says to convert);
- `tile.arange` takes constant bounds;
- Nova code cannot call a kernel (it is launched, not called).

The interpreter skips kernels, so a program with kernels still runs there.

## 2. Through MLIR to Triton IR

```
Nova @kernel ──nova-lower──▶ tile dialect ──--tile-to-ttir──▶ Triton IR (text) ──triton.compile──▶ TTGIR ▶ LLVM IR ▶ PTX
```

**The tile dialect** (`include/Tile/`) is Nova's level above Triton IR:
- **the kernel:** a `func.func` marked `tile.kernel`, with Tensor parameters as `!tile.ptr<f32>`, ints as `i32` and
  floats as `f32` (Triton's types; a double literal in a kernel is `f32`);
- **blocks:** builtin ranked tensors, and arithmetic on them is plain `arith`, elementwise, as in Triton;
- **its own ops:** only what is not arithmetic: `tile.program_id`, `tile.arange`, `tile.splat`, `tile.load` and
  `tile.store`;
- **verifiers:** a range's length matches its type and is a power of two, offsets and masks have one shape, and a
  pointer's element type is what is loaded or stored.

**Triton IR as text.** Triton is built on its own MLIR and LLVM, pinned to versions of its own. Linking its dialects
into Nova (LLVM 20) would tie Nova's build to Triton's. So `--tile-to-ttir` writes Triton IR as text, the way a
front end writes C, and Triton's compiler parses it with its own dialects (`triton.compile` on a `.ttir` file).
The forms are Triton's own, as its dumps show them (`compiler/kernels/triton/ir/`):
- a kernel is a `tt.func` whose pointer arguments are marked `tt.divisibility = 16` (PyTorch aligns its data);
- `tile.program_id` and `tile.arange` become `tt.get_program_id` and `tt.make_range`;
- a load or store through a pointer becomes `tt.splat` of the pointer to a block of pointers, `tt.addptr` of the
  offsets, then `tt.load` (masked lanes get 0, `tt.load`'s *other*) or `tt.store`.

The cost of text is no type-checked link between the two. Tests cover it: Triton's compiler itself is the check (§3).

## 3. Tools and tests

```
nova-lower add.nova                          the tile dialect
nova-compile add.nova --emit=ttir -o add.ttir   Triton IR (without --emit=ttir the kernels are left out)
nova-translate --tile-to-ttir kernels.mlir   the same, from the tile dialect
python compiler/kernels/nova/compile_ttir.py add.ttir [--dump DIR]   Triton's compiler: TTGIR, LLVM IR, PTX, cubin
python compiler/kernels/nova/run_kernel.py add.ttir add   on a GPU: launched on PyTorch tensors, checked and timed
sbatch compiler/kernels/nova/run_sol.sh      all of it on a SOL A100
```

Checked locally and in CI:
- `test/Tile/ops.mlir`: the dialect's text and its verifier's errors;
- `test/Tile/ttir.mlir`: the Triton IR written;
- `test/Kernel/add.nova`: Nova to the tile dialect and to Triton IR, with the host program still running;
- `test/Kernel/errors.nova`: the check pass's errors;
- `test/Kernel/triton.nova`: Triton 3.2's own compiler takes Nova's IR to a cubin for sm_80 with no GPU. CI
  installs Triton for this; locally it runs when `NOVA_TRITON_PYTHON` names a Python that has Triton.

Not yet checked: running on a GPU. `run_kernel.py` needs SOL, and its numbers will be recorded here once run.

## 4. Decisions

| Decision | Chosen | Not chosen, and why |
|---|---|---|
| How Nova reaches Triton | Triton IR as text, compiled by Triton | Linking Triton's dialects: ties Nova to Triton's pinned LLVM. Emitting Triton's Python DSL: a detour through Python's AST, and its errors would point at generated Python |
| Kernel syntax | `@kernel def` with a `tile` module, like `qpu` | A new `kernel` keyword: the annotation machinery (`@memory`, `@fidelity`) already carries per-function facts through the parser and the lowering |
| Block values | Builtin ranked tensors and `arith` | Ops of Nova's own for block arithmetic: Triton IR uses arith on tensors, so the export is one to one |
| Block sizes | Fixed at compile time, powers of two | Sizes from arguments: Triton specializes on them anyway (`tl.constexpr`); D2's autotuning picks among compiled sizes |
| Scalars in kernels | int as i32, float as f32 | i64 and f64, as Nova's host code: GPU indices are 32-bit and f64 is 1/64 of the A100's FP32 rate |

## 5. What comes next

- **D2:** `tile.dot`, 2D blocks (`tile.arange` along an axis, broadcasting), `for` loops lowered to `scf.for`, and
  `num_warps` and `num_stages`. Then the matmul written in Nova, against the step-A table: CUDA pipelined at 82% of
  cuBLAS, Triton at 95% (4096³).
- **D3:** FlashAttention's forward pass (online softmax: running max and sum, Q against streamed K and V tiles),
  checked against PyTorch's `scaled_dot_product_attention`.
- **D4:** decode attention reading keys and values through NovaLM's block tables (paged), the KV layout of L3.
- **L7:** NovaLM on the GPU with these kernels, token for token against its CPU path.
