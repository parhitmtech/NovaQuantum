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
tensor code into graph operations, then `--convert-graph-to-nova` tidies and lowers them again. It runs after autodiff,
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
| `softmax`, `rms_norm`, `silu`, `rope` | what models are written in, each in the ops above by `--graph-decompose` |

**Two levels.** The model operations are what PyTorch hands over and what a reader recognises; R4's fused kernels and
R6's rewrites will want to see a whole `softmax`. `--graph-decompose` writes each the way Hugging Face's Llama computes
it, in the same order (the mean of RMSNorm divides, as `torch.mean` does; softmax subtracts the largest first), so its
numbers are the ones to compare against.

**One `linalg.generic` for each primitive.** Loops, maps saying which element each loop point reads and writes, and a
body for one element: an element-wise op, a reduction, a permute, a broadcast and a (batched) product are all generics
with different maps. Ops that only move elements become `tensor` slices and reshapes, which bufferization usually turns
into views. Where Nova's runtime has the op, the arithmetic is its own, in its order (a product sums `acc + a * b`
from the first `k` up, `relu` and `sigmoid` use its formulas), so an `f64` graph gives the runtime's numbers on either
path. No tiling or fusion yet: that is R4.

**Checked against numpy.** `test/Run/graph-llama-layer.mlir` runs one Llama decoder layer in `f32`: an embedding
lookup, RMSNorm, query, key and value projections, rotary positions, grouped-query attention (4 query heads sharing 2
key/value heads) with a causal mask, softmax, the output projection, and a SwiGLU MLP, with both residual adds. Every
element is within 1.2e-6 of numpy's double-precision result. `test/Run/Inputs/llama_layer.py` writes that test, numpy's
answer included, so the test itself needs no Python.

## Limits

- On Nova's runtime only `f64` runs, since it holds doubles; `f32` runs through `--convert-graph-to-linalg`.
- R3's operations run through `nova-opt`, `mlir-opt` and `mlir-runner`, not yet `nova-compile`, so Nova programs cannot
  use them yet (R4).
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
- Few test programs repeat work, so most compile to what they did; time has not been measured.
