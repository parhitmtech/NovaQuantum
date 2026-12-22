# The graph IR: tensor programs as graphs of values

The `graph` dialect writes a tensor program as a graph of pure operations on values, the way XLA's HLO and PyTorch's FX
graphs do. It is R1 of the [roadmap](ROADMAP.md): the level that later steps capture programs into (R2, R5), rewrite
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

- `graph.import` is the tensor itself if nothing in the function can write a tensor (no write, no call), and a copy
  otherwise, so a later `nova.set` cannot change the value;
- `graph.export` hands over the value's own tensor if nothing else can see it: a graph operation made it, the export is
  its only use, and in the same block (in a loop, one value could be exported many times). Otherwise it is a copy.

`test/Run/graph.mlir` runs a training-style step as a graph and as the same nova ops, plain, fused and in the JIT, and
counts the elements that differ in any bit: none, with every tensor freed.

## Limits

- Graphs are written in `.mlir` only; capturing them from Nova programs is R2.
- Only `f64` runs, since Nova's runtime holds doubles; `f32` parses and checks.
- `graph.import` gives a matrix (`tensor<?x?xf64>`), as Nova's tensors are rank 2.
- A graph value is used only by graph operations, so it cannot be passed to a function, returned, or carried through
  a loop; `graph.export` it first.
- An unused graph operation is removed, so a shape error it would have raised at run time is not raised.
- A call counts as a possible write, so it makes every import in its function a copy.
