# The graph IR: tensor programs as graphs of values

The `graph` dialect writes a tensor program as a graph of pure operations on values, the way XLA's HLO and PyTorch's FX
graphs do. It is R1 of the [roadmap](ROADMAP.md): the level that later steps capture programs into (R2 below, R5), rewrite
(R6) and generate kernels from (R4).

```mlir
%x = graph.import %tx : !nova.tensor<f64> -> tensor<?x?xf64>
%w = graph.import %tw : !nova.tensor<f64> -> tensor<?x?xf64>
%p = graph.matmul %x, %w : tensor<?x?xf64>, tensor<?x?xf64>
%r = graph.relu %p : tensor<?x?xf64>
%out = graph.export %r : tensor<?x?xf64> -> !nova.tensor<f64>
```

```
nova-opt prog.mlir --canonicalize --cse              the graph, tidied
nova-opt prog.mlir --convert-graph-to-nova           as nova ops
nova-compile prog.mlir -o prog                       run (also with --fuse, or --run for the JIT)
nova-compile prog.nova --graph -o prog               a Nova program's graphs captured and compiled to loops (R2, R4)
```

## Why a second level

A `!nova.tensor` is a buffer: `nova.set` can change it, so two equal `nova.matmul`s make two tensors that may later
differ, and no pass can merge them without proving nothing writes either. A graph value never changes. That makes the
usual compiler work simple and safe on it: merging equal operations, removing what nothing uses, reordering, and later
rewriting whole subgraphs. The shape is also part of the type, so a mismatch is found when compiling, not when running.

## The operations

Values are MLIR's builtin `tensor<..>` type; `?` is a size known only when the program runs.

| Operations | What they do |
|---|---|
| `add`, `sub`, `mul`, `div` | element-wise, on two tensors of one shape |
| `relu`, `sigmoid`, `tanh` | each element |
| `mul_scalar`, `add_scalar` | each element and a number |
| `broadcast_rows` | a 1 x n row repeated to the shape of an m x n tensor |
| `matmul`, `transpose`, `sum_rows`, `mse_loss` | on matrices |
| `zeros`, `ones` | a tensor of that shape, one size operand for each `?` |
| `import`, `export` | the border with Nova's tensors |

There is no implicit broadcasting, as in XLA: a row added to a matrix is written `broadcast_rows`, so every
operation's shape rule is plain. Each rule works out the result's type from the operands' types: the parser fills it
in, the verifier checks one that is written. Two sizes agree if they are equal or one is `?`, and the known one wins, so
`tensor<4x?xf64>` and `tensor<?x8xf64>` give `tensor<4x8xf64>`; `4` and `5` are an error.

## Rewrites that keep every bit

A rewrite is allowed only if it gives the same bits for every input, NaN and -0 included, so a program prints exactly
what it printed without it:

- `transpose(transpose(x))` is `x`; `relu(relu(x))` is `relu(x)`;
- `x * 1.0` is `x`, and `x + -0.0` is `x`.

Not `x + 0.0`, since `-0.0 + 0.0` is `+0.0`, and not `(x * a) * b` to `x * (a * b)`, which rounds once less. Equal
operations are merged and unused ones removed. Rewrites that change the last bits, as XLA allows, would need a flag and
tests that compare within a tolerance (R6).

## Lowering to Nova

`--convert-graph-to-nova` (`lib/Conversion/GraphToNova.cpp`) runs first in `nova-compile` and in the `nova-to-llvm`
pipeline, so autodiff, fusion, memory budgets and reference counting see `nova` ops only; a program without graph ops
does not change. It tidies the graph while its operations are still pure, then lowers each to its `nova` op. An add of
a broadcast row becomes Nova's add of the row itself, without the full-size temporary.

The border needs care, because a value never changes and a Nova tensor can:

- `graph.import` is the tensor itself unless something may write a tensor between the import and the last graph
  operation that reads it; then it is a copy, so a `nova.set` in between cannot change the value;
- `graph.export` hands over the value's own tensor when no one can tell: a graph operation made it, in the same block
  (in a loop, one value could be exported many times), and either every use of the export is a nova operation that only
  reads it, or it is the value's only export and nothing may write a tensor while the graph still reads the value.
  Otherwise it is a copy. A returned export, or one given to a call, is never shared: the caller could write it.

`test/Run/graph.mlir` runs a training-style step as a graph and as the same nova ops, plain, fused and in the JIT, and
counts the elements that differ in any bit: none, with every tensor freed.

## Capturing graphs from Nova programs (R2)

```
nova-compile prog.nova --graph -o prog
```

`--nova-capture-graphs` (in `lib/Analysis/MemoryReport.cpp`, beside the shape analysis it reads) turns ordinary Nova
tensor code into graph operations, then `--convert-graph-to-nova` tidies and lowers them again (since R4, `--graph`
compiles those it can to loops instead, and `--graph-runtime` keeps this way). It runs after autodiff,
so the backward pass is captured too, and before fusion and the memory analysis, which see the program as it will run.

```python
def step(Tensor x, Tensor w, Tensor b) -> Tensor:
    Tensor h = relu(x @ w + b)
    Tensor g = relu(x @ w + b)
    return h + g
```

Without `--graph` this is seven tensor operations; with it, four, as the two `relu(x @ w + b)` are one. The program prints
what it printed before.

- **Only what is proved.** The memory budgets' shape analysis gives each tensor's sizes as formulas in what is known only
  at run time (`n x 128`). An operation is captured if, in every run of its function the analysis follows from `main`,
  its operands are matrices of doubles whose sizes agree as formulas, so it cannot fail. An operation that could fail
  stays a nova operation with its run-time error, which is also what makes removing an unused graph operation safe.
  A function the analysis cannot follow at every call, such as one that calls itself, is not captured.
- **The same forms as Nova's runtime.** `x + row` and `row + x` become a `broadcast_rows` and an add, `x - row` likewise;
  `row - x`, which the runtime rejects, is left to reject it.
- **Known sizes in the types.** Where every call agrees on a size, the import's type has it (`tensor<4x3xf64>`), and
  `?` elsewhere. A size in an import's type is a promise nothing checks at run time, as `tensor.cast`'s is, so only the
  capture pass writes one.
- **Writes cut the graph.** A value is read as a graph value up to the next operation that may write a tensor, an
  in-place all-reduce included. After it the tensor is imported again, so the read sees the write.
- **Exports.** Each captured operation's result is exported just after it, and every use outside the graph reads the
  export; exports nothing uses are removed.

`test/Run/graph-capture.nova` trains a small network with and without `--graph`, plain, fused and in the JIT: the same
output, every tensor freed, and a lower peak (3,640 bytes against 4,024). Every test and example program that compiles
prints the same with `--graph`.

## Language models (R3)

R3 adds what a Llama decoder layer is written in, and a second way to run graphs: through MLIR's `linalg`, `tensor`
and `math` dialects to LLVM, for `f32` and `f64` alike, without Nova's runtime.

```
nova-opt layer.mlir --graph-decompose --convert-graph-to-linalg | mlir-opt <bufferize, lower to LLVM> | mlir-runner
```

| Operations | What they do |
|---|---|
| `exp`, `rsqrt`, `neg` | each element |
| `reduce_sum`, `reduce_max` | along one axis, which stays with size 1 (PyTorch's `keepdim=True`) |
| `broadcast` | a tensor repeated along its dimensions of size 1 to the result's sizes; the only op that broadcasts |
| `reshape`, `permute`, `slice`, `concat` | elements moved, none computed; `reshape` needs both shapes known |
| `gather` | the rows of a table that integer ids name: an embedding lookup |
| `convert` | `f64` to `f32` and back |
| `matmul` | now batched as well: `(batch..., m, k)` by `(batch..., k, n)` |
| `softmax`, `rms_norm`, `silu` | what models are written in, each in the ops above by `--graph-decompose` |
| `rope` | rotary positions, lowered as one loop (R4) |

**Two levels.** The model operations are what PyTorch hands over and what a reader recognises; R4's fused kernels and
R6's rewrites will want to see a whole `softmax`. `--graph-decompose` writes each the way Hugging Face's Llama computes
it, in the same order (the mean of RMSNorm divides, as `torch.mean` does; softmax subtracts the largest first), so its
numbers are the ones to compare against.

**One `linalg.generic` for each primitive.** Loops, maps saying which element each loop point reads and writes, and a
body for one element: an element-wise op, a reduction, a permute, a broadcast and a (batched) product are all generics
with different maps. Ops that only move elements become `tensor` slices and reshapes, which bufferization usually turns
into views. Where Nova's runtime has the op, the arithmetic is its own, in its order (a product sums `acc + a * b`
from the first `k` up, `relu` and `sigmoid` use its formulas), so an `f64` graph gives the runtime's numbers on either
path. Fusion and tiling came with R4, below.

**Checked against numpy.** `test/Run/graph-llama-layer.mlir` runs one Llama decoder layer in `f32`: an embedding
lookup, RMSNorm, query, key and value projections, rotary positions, grouped-query attention (4 query heads sharing 2
key/value heads) with a causal mask, softmax, the output projection, and a SwiGLU MLP, with both residual adds. Every
element is within 1.2e-6 of numpy's double-precision result. `test/Run/Inputs/llama_layer.py` writes that test, numpy's
answer included, so the test itself needs no Python.

## Code generation (R4)

```
nova-compile prog.nova --graph -o prog            captured graphs as fused loops in tiles of 32
nova-compile prog.nova --graph --graph-tile=0     fused, not cut into tiles
nova-compile prog.nova --graph --graph-runtime    the graphs on Nova's runtime, as in R2
nova-compile prog.nova --graph --gpu              the graphs as GPU kernels (compiled, not yet run on a GPU)
```

R4 makes the `linalg` path fast and brings it into `nova-compile`, so a Nova program's captured graphs run as code the
compiler writes rather than as calls to the runtime, with the runtime's numbers to the bit.

**Elements moved, not copied.** `permute`, `transpose`, `broadcast`, `reshape` and `slice` become maps that the loops
reading them read through, so the moved elements are never written out; a reshape is one split or join of dimensions,
and RoPE is one loop (its partner element is `(d + dh/2) mod dh`). A move whose map divides, a join or a flatten, is
made as a copy and a free `collapse_shape`, since a loop read through a `floordiv` or a `mod` cannot be tiled (MLIR
slices its input wrongly). The Llama layer goes from 62 loops to 20 and from 64 tensors to 7, with the same bits.

**Fusion that never computes twice.** `--graph-fuse` merges an element-wise loop into the loop that reads it only where
the reader uses each of its values once: its map names every parallel loop. A product's left side, read along `i` and
`k`, is used once for every column `j`, so it is not merged. MLIR's own fusion, without that rule, made the layer
slower (0.31 s to 0.46 s): `silu(u)` was computed again for every column of the product it fed.

**Tiles that fit the cache.** `--graph-tile=tile=N` cuts each chain's last loop into tiles of its last two parallel
dimensions, `N x N`, and computes every loop only it reads tile by tile inside it, so their results are never written
out whole. A product's sum is then cut into steps of `N` along `k`, kept in order, so the additions and their order are
the ones before. Three 32 x 32 tiles of `f32` are 12 KB, in any core's L1 cache; at 64 they are 48 KB and the gain is
gone. `bench/graph` times it (`gen_bench.py` writes the programs, `bench.sh` runs them):

| `f32`, one core | One loop for each op | MLIR's fusion | `--graph-fuse` | and `--graph-tile` |
|---|---|---|---|---|
| `silu(A @ B + bias)`, 1024 x 1024 | 3.4 s | | | 0.091 s |
| A Llama layer: 128 positions, width 512, 8 query heads on 4 key/value heads | 0.31 s | 0.46 s | 0.32 s | 0.023 s |

Every way gives the same bits of a checksum of the whole output.

**In `nova-compile`.** `--nova-graph-loops` (`lib/Conversion/GraphLoops.cpp`) makes each captured graph whose sizes are
numbers a function of its own, `@nova_graph_N`, called where its first export was. It takes the tensors the graph
imports and the numbers it uses, and returns its exports, which it makes with `nova.zeros`. `nova.elements` gives a
tensor's numbers where they are, as a memref: an import is read in place, and the last loop of each export writes
straight into the export's tensor. Reference counting needs nothing new, since the call is a call. The buffers in
between are freed after their last use (`--nova-graph-buffers`, MLIR's deallocation, on those functions only). A graph
stays on the runtime if a size is known only at run time, a value where it meets Nova is not a matrix of doubles, an
import comes after its first export, or something may write a tensor between its first import and the call. Two graphs
joined by a Nova tensor, one exporting what the other imports after a write, are two functions.

| A gated layer, `tanh(x @ w + b) * sigmoid(b + x @ w)`, 512 x 512 doubles | Seconds |
|---|---|
| As written | 0.61 |
| `--graph --graph-runtime` | 0.30 |
| `--graph --graph-tile=0` | 0.18 |
| `--graph` (tiles of 32) | 0.08 |

All four print the same numbers (`bench/graph/layer.nova`).

**The same bits, checked.** With `NOVA_EXACT` set, a compiled program prints every float exactly, in hexadecimal (`%a`),
so equal text is equal bits. `test/Run/graph-differential.nova` writes random programs from a seed: sizes around the
tile (1, 2, 5, 7, 31, 32, 33, 40, 64, 70), products, bias rows, `relu`, `sigmoid`, `tanh`, scaling by numbers not exact in
binary, transposes, row sums, division, writes between graphs and training steps. It compiles each five ways (as
written, on the runtime, and in tiles of 32, 7 and none) and checks that every printed element has the same bits and
every tensor is freed; a difference is reported with both values and how many units in the last place apart they are.
Seeds 1 to 5, 112 programs and 270 graphs, give the same bits; a `sigmoid` written `e^x / (1 + e^x)` is caught at one
unit in the last place. The runtime is built with `-ffp-contract=off`: on a CPU with fused multiply-add, the C
compiler otherwise fused its product's `a * b + c`, one unit off the loops.

**On a GPU, compiled only.** With `--graph --gpu` the graphs' loops are GPU kernels instead, as the tensors' elements are
on the GPU. They are not cut into cache tiles: after bufferization each loop nest becomes parallel loops, cut into
blocks of 8 x 32 elements, the last dimension block x and thread x so a warp reads 32 neighbouring numbers
(`--nova-graph-gpu`, `lib/Conversion/GraphGpu.cpp`), then MLIR's passes make each a kernel, compiled to PTX. A sum stays
in order in its thread, and each multiply and add is rounded on its own (`mul.rn`, `add.rn`, never `fma`), so the
numbers are the CPU's except those of functions such as `exp`, which are CUDA's. The program launches the kernels
through `mgpuLaunchKernel` and the like, which the GPU's runtime defines: on each thread's own stream, after the
runtime's own work, each module loaded once and each buffer from the runtime's pool. Without CUDA's library of `exp` and
the like, a graph that needs one stays on the runtime. `test/Run/graph-gpu.nova` checks what is compiled; the kernels and
the runtime's `mgpu*` functions have not run on a GPU yet.

## Limits

- On Nova's runtime only `f64` runs, since it holds doubles; `f32` runs through `--convert-graph-to-linalg`.
- Nova's language has no syntax yet for R3's operations, and a graph written by hand and given to `nova-compile` runs on
  Nova's runtime: only captured graphs are compiled to loops.
- Only graphs whose sizes are all numbers are compiled to loops; one with a `?` runs on the runtime.
- One copy is left: a graph's last loop can write into its product's buffer, which is then copied into the export.
- The same bits hold where both sides call the same math library (the C library's `exp` and `tanh`, or CUDA's on a GPU)
  and the runtime is built without fused multiply-add; another C library can differ in the last bit.
- The GPU kernels have not run on a GPU, and they are simple: one output a thread, no shared memory, no tensor cores.
  Fast kernels would use fused multiply-adds, split sums or tensor cores, which change the bits (R7 and the GPU runs).
- The memory analysis counts the runtime's way of running a graph, which needs at least as many tensors as the loops; a
  loop's buffers are not Nova's tensors, so the runtime's budget does not count them.
- `reshape`, and the decompositions of `softmax`, `rms_norm` and `rope`, need the sizes they reshape or repeat to be
  known.
- An id outside the table stops the program, but its message is lost: `cf.assert` prints it with `puts`, and `abort`
  does not flush a piped stdout. An unused `gather` is removed like any pure operation, check included.
- Imports are matrices, as Nova's tensors are rank 2 here; batched (rank 3) products are not captured.
- A graph value is used only by graph operations, so it cannot be passed to a function, returned, or carried through
  a loop; `graph.export` it first.
- In a hand-written graph, an unused graph operation is removed, so a shape error it would have raised at run time is not
  raised. Captured graphs have none that could fail.
- An operation that does not say what it does to memory (`nova.print`) counts as one that may write an export it is
  given, so that export is a copy.
- Inside a loop, a tensor is imported again rather than the import before the loop reused, so equal operations inside
  and outside the loop are not merged.
