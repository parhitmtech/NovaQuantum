# A map of Nova

This is the whole project on one page: what runs a Nova program, which intermediate representations (IRs) it passes
through, which parts are current and which are legacy, and where each part lives. The details are in the documents it
links to.

Status words used below:

- **current**: the path new work builds on.
- **legacy**: still used, but meant to be replaced.
- **not run yet**: compiles and passes its tests, but has never run on the hardware it is for.

## 1. The big picture

Nova is a statically typed language for machine learning. Tensors are part of the language, and the compiler knows
their sizes, so it can check memory, fuse operations and split work across devices before a program runs.

There are two ways to run a program. Both start with the same front end.

```
                          prog.nova
                              |
        front end (shared): lexer -> parse tree -> check pass
                              |
            +-----------------+------------------+
            |                                    |
   nova prog.nova                       nova-compile prog.nova
   (the interpreter, legacy)            (the MLIR compiler, current)
            |                                    |
   lower.cc: interpreter IR             LowerTree.cpp: the nova dialect (SSA)
   (a flat list of instructions)                 |
            |                           passes: autodiff, memory budgets,
   optional --optimize passes           parallelism, graph capture, fusion
            |                                    |
   interpreter loop runs it,            graph dialect -> linalg -> loops (--graph)
   tensor math in C++ (tensor.cc)       other nova ops -> calls into the C runtime
                                                 |
                                        LLVM -> native executable (clang links it)
```

Today the interpreter runs every program. Of the 161 test and benchmark programs it runs (the others test errors, or are
quantum programs that only `nova-compile` runs), the MLIR compiler compiles 72; the others use classes, containers, strings, imports or `lm_*`, which it cannot lower
yet. Phase N of the [roadmap](ROADMAP.md) closes that
gap, and then the interpreter stays as the reference that compiled code is tested against (section 7).

## 2. One program, step by step

This program is used for every step below:

```python
def layer(Tensor x, Tensor w) -> Tensor:
    return relu(x @ w)

ignite:
    Tensor x = ones(2, 3)
    Tensor w = ones(3, 2)
    Tensor y = layer(x, w)
    print(y)
```

Both paths print the same thing:

```
[[3.0000, 3.0000],
 [3.0000, 3.0000]]
```

### Step 1: the front end (shared)

| Stage | File | What it does |
|---|---|---|
| Imports | [imports.cc](../compiler/src/frontend/imports.cc) | `orbit a.b` finds `a/b.nova`, or the standard library |
| Lexer | [lexer.cc](../compiler/src/frontend/lexer.cc) | Text to tokens; indentation becomes INDENT and DEDENT tokens |
| Parser | [parse.cc](../compiler/src/frontend/parse.cc) | Tokens to a flat parse tree, with error recovery |
| Check pass | [check.cc](../compiler/src/frontend/check.cc), [check_types.cc](../compiler/src/frontend/check_types.cc) | Names, scopes and static types; every error is reported before anything runs |

Both the interpreter and `nova-compile` call this same code, so a program has one meaning and one set of errors.
The error codes are in [ERRORS.md](ERRORS.md) and the grammar in [GRAMMAR.md](GRAMMAR.md).

### Step 2a: the interpreter path (`nova prog.nova`)

[lower.cc](../compiler/src/frontend/lower.cc) turns the checked tree into the interpreter IR, a list of instructions
whose variables are numbered slots (`mem[7]`). `nova prog.nova --dump-ir` prints it. The function `layer` becomes:

```
[  0]  TENSOR_CALL op=10 result->mem[3] args=[0,1]     x @ w
[  1]  TENSOR_RELEASE mem[1]                           w is no longer needed here
[  2]  TENSOR_RELEASE mem[0]
[  3]  TENSOR_CALL op=20 result->mem[4] args=[3]       relu
[  4]  TENSOR_RELEASE mem[3]
[  5]  ASSIGN      mem[2] <- mem[4]
[  6]  TENSOR_RELEASE mem[4]
[  7]  RET         mem[2]
```

- `TENSOR_RELEASE` comes from the tensor-free pass ([tensor_release.cc](../compiler/src/opt/tensor_release.cc)): each
  tensor is freed right after its last use.
- `--optimize` adds constant folding, copy propagation, dead-code removal, loop-invariant code motion and inlining
  ([compiler/src/opt/](../compiler/src/opt/)).
- The interpreter loop ([interp_core.cc](../compiler/src/runtime/interp_core.cc)) runs one instruction at a time.
  Tensor instructions call C++ ([tensor.cc](../compiler/src/runtime/tensor.cc)), and autograd keeps a tape while the
  program runs ([autograd.cc](../compiler/src/runtime/autograd.cc)).

So the interpreter is slow for loops over numbers, but its tensor math is compiled C++.

### Step 2b: the compiler path (`nova-compile prog.nova -o prog`)

[LowerTree.cpp](../compiler/mlir/lib/Lower/LowerTree.cpp) turns the same checked tree into the `nova` MLIR dialect, in
SSA form. `nova-compile prog.nova --emit=mlir` prints it:

```mlir
func.func @layer(%arg0: !nova.tensor<f64>, %arg1: !nova.tensor<f64>) -> !nova.tensor<f64> {
  %0 = nova.matmul %arg0, %arg1 : !nova.tensor<f64>
  %1 = nova.relu %0 : !nova.tensor<f64>
  return %1 : !nova.tensor<f64>
}
```

Then passes run on it, in this order ([NovaToRuntime.cpp](../compiler/mlir/lib/Conversion/NovaToRuntime.cpp) and
[nova-compile.cpp](../compiler/mlir/tools/nova-compile/nova-compile.cpp)):

1. **Autodiff** ([Autodiff.cpp](../compiler/mlir/lib/Conversion/Autodiff.cpp)): `backward` becomes ordinary ops at
   compile time. No tape is kept while running.
2. **Parallelism, if asked for** (`--data-parallel`, `--tensor-parallel`, `--zero`): the program is split into ranks
   and the collectives it needs are inserted ([DISTRIBUTED.md](DISTRIBUTED.md)).
3. **Memory** (`--memory-report`, `--memory-budget`): peak memory is worked out from the sizes in the types. If it
   does not fit, micro-batching or recomputation is tried ([MEMORY_BUDGETS.md](MEMORY_BUDGETS.md)). For this
   program, `main`'s peak is 160 bytes.
4. **Graph capture, with `--graph`**: tensor ops whose shapes are proved become the `graph` dialect. Here the compiler
   proves `layer` is only called with a 2 x 3 and a 3 x 2 tensor:

   ```mlir
   %0 = graph.import %arg0 : !nova.tensor<f64> -> tensor<2x3xf64>
   %1 = graph.import %arg1 : !nova.tensor<f64> -> tensor<3x2xf64>
   %2 = graph.matmul %0, %1 : tensor<2x3xf64>, tensor<3x2xf64>
   %3 = graph.relu %2 : tensor<2x2xf64>
   %4 = graph.export %3 : tensor<2x2xf64> -> !nova.tensor<f64>
   ```

   Graphs then go to MLIR's `linalg`, are fused and tiled for the cache, and become loops that read and write the
   tensors in place ([GRAPH_IR.md](GRAPH_IR.md)).
5. **Tidy-up and freeing**: canonicalization, common-subexpression elimination, then each tensor freed after its last
   use ([FreeTensors.cpp](../compiler/mlir/lib/Conversion/FreeTensors.cpp)).
6. **To LLVM**: `nova` ops that are not loops become calls into the C runtime
   ([nova_runtime.c](../compiler/mlir/runtime/nova_runtime.c)), then everything becomes LLVM IR. Clang optimizes it
   and links the executable. `--run` uses LLVM's JIT instead and writes no file.

## 3. The three IRs

| IR | What a value is | Made by | Used by | Status |
|---|---|---|---|---|
| Interpreter IR | A numbered slot that can be overwritten | [lower.cc](../compiler/src/frontend/lower.cc) | `nova` | legacy: replaced program by program (phase N) |
| `nova` dialect | An SSA value; a tensor is a buffer that `nova.set` can change | [LowerTree.cpp](../compiler/mlir/lib/Lower/LowerTree.cpp) | `nova-compile` | current: the whole program |
| `graph` dialect | A tensor value that never changes, with its shape in its type | graph capture (`--graph`), the torch.export importer (R5) | `nova-compile --graph` | current: the tensor parts only |

**Why the graph dialect is a second level, not a replacement** ([GRAPH_IR.md](GRAPH_IR.md), "Why a second level"):
in the `nova` dialect a tensor is a buffer, so two equal matrix multiplies may later hold different values, and no pass
can merge or reorder them without proving nothing writes to either. A graph value never changes, so merging,
deleting, reordering and fusing become simple and safe. Loops, prints and variables still need the `nova` dialect.
PyTorch (Python code and FX graphs) and XLA (HLO graphs) are split the same way.

Two more dialects sit beside these, for other targets:

| Dialect | For | Document |
|---|---|---|
| `tile` | GPU kernels written in Nova (`@kernel`), exported as Triton IR | [KERNELS.md](KERNELS.md) |
| `qnova` and `atom` | Quantum circuits, then a neutral-atom machine's timed instructions | [QUANTUM.md](QUANTUM.md), [QUANTUM_MACHINE.md](QUANTUM_MACHINE.md) |

## 4. The tools

| Tool | What it does | Source |
|---|---|---|
| `nova` | Checks and interprets a program; also `--check`, `--repl`, `--debug`, `--dump-ir` | [main.cc](../compiler/src/driver/main.cc) |
| `nova-compile` | A program (or a circuit) to a native executable, in one process | [nova-compile.cpp](../compiler/mlir/tools/nova-compile/nova-compile.cpp) |
| `nova-opt` | Runs single passes on MLIR text; used by the lit tests | [nova-opt.cpp](../compiler/mlir/tools/nova-opt/nova-opt.cpp) |
| `nova-lower` | A program to the `nova` dialect, as text | [nova-lower.cpp](../compiler/mlir/tools/nova-lower/nova-lower.cpp) |
| `nova-translate` | OpenQASM to and from `qnova`; Triton IR out of `tile` | [nova-translate.cpp](../compiler/mlir/tools/nova-translate/nova-translate.cpp) |
| `nova_export.py` | A PyTorch model, through torch.export, to the `graph` dialect (R5) | [nova-export/](../compiler/mlir/tools/nova-export/) |
| Language server | Errors, hover, go to definition, outline and completion in the editor | [compiler/lsp/](../compiler/lsp/) |

## 5. The runtimes

What a running program calls into.

| Runtime | Language | Used by | What it holds |
|---|---|---|---|
| Interpreter runtime | C++ | `nova` | [tensor.cc](../compiler/src/runtime/tensor.cc), [autograd.cc](../compiler/src/runtime/autograd.cc), objects, containers, `lm_*` ([lm.cc](../compiler/src/runtime/lm.cc)), `vdb_*` ([vdb.cc](../compiler/src/runtime/vdb.cc)), Hugging Face |
| C runtime | C | `nova-compile` | [nova_runtime.c](../compiler/mlir/runtime/nova_runtime.c) (tensors), [nova_ranks.c](../compiler/mlir/runtime/nova_ranks.c) (ranks as threads), [nova_quantum.c](../compiler/mlir/runtime/nova_quantum.c) (circuit simulator), [nova_vdb.c](../compiler/mlir/runtime/nova_vdb.c) |
| GPU runtime | CUDA | `nova-compile --gpu` | [compiler/mlir/runtime/gpu/](../compiler/mlir/runtime/gpu/): the circuit simulator, G1's tensor kernels, and the collectives in `dist/` |
| NovaLM | Rust | `lm_*` | Model weights (`.nvw`), Llama inference, the paged KV cache; a submodule in [compiler/third_party/](../compiler/third_party/) |
| NovaDB | Rust | `vdb_*` | Vector search (HNSW); a submodule in [compiler/third_party/](../compiler/third_party/) |

The interpreter runtime and the C runtime implement the same tensor operations twice. The differential test
(section 7) checks that they agree to the last bit.

## 6. The GPU paths

| Path | What it is | Ran on a GPU? |
|---|---|---|
| Hand-written CUDA kernels | [compiler/kernels/](../compiler/kernels/): matrix-multiply kernels (D1 to D4) | yes, on SOL's A100s |
| Nova `@kernel` through Triton | The `tile` dialect to Triton IR, compiled by Triton ([KERNELS.md](KERNELS.md)) | yes, on SOL's A100s |
| NovaLM on the GPU | Llama inference and tensor-parallel inference, in Rust with CUDA | yes, on SOL's A100s |
| Circuit simulator | [nova_quantum_gpu.cu](../compiler/mlir/runtime/gpu/nova_quantum_gpu.cu) | yes, on an A100 |
| Collectives | [runtime/gpu/dist/](../compiler/mlir/runtime/gpu/dist/): ring, direct exchange, across nodes | yes, on SOL, up to 2 nodes |
| G1: training on GPUs | Hand-written tensor kernels in the GPU runtime | not run yet |
| G2: `--fuse --gpu` | Element-wise chains compiled to PTX by the compiler ([FUSION.md](FUSION.md)) | not run yet |
| R4: `--graph --gpu` | Graph loops mapped to GPU blocks and threads, compiled to PTX | not run yet |

## 7. How correctness is checked

| Test | What it checks | Where |
|---|---|---|
| Golden tests | 239 programs run by the interpreter; output must match `.expected` (or `.error`) exactly | [compiler/tests/](../compiler/tests/) |
| Lit tests | Each MLIR pass on small inputs, with FileCheck; programs compiled and run | [compiler/mlir/test/](../compiler/mlir/test/) |
| Differential test | Every program that compiles natively runs both ways; stdout, stderr and exit status must be identical | [difftest.py](../compiler/mlir/utils/difftest.py) |
| Random graph programs | R4's fused and tiled code against the runtime, every element's bits (`NOVA_EXACT`) | [compiler/mlir/test/Run/](../compiler/mlir/test/Run/) |
| PyTorch models | The importer's output against PyTorch, within a proved error bound (R5) | [torch_models.py](../compiler/mlir/test/Run/Inputs/torch_models.py) |
| Circuits | Every compiled circuit against its logical form on a simulator; Qiskit from outside | [qiskit_check.py](../compiler/mlir/utils/qiskit_check.py) |
| Fuzzing | The front end on random input | [compiler/fuzz/](../compiler/fuzz/) |

CI runs all of it on every pull request.

## 8. Around the compiler

| Part | What it is | Status |
|---|---|---|
| [editors/vscode/](../editors/vscode/) | The VS Code extensions "Nova Compiler" and "Nova Quantum Compiler" | current |
| [frontend/](../frontend/), [server/](../server/), [deploy/](../deploy/) | The web IDE, its server and NovaBot, deployed on EC2 ([IDE.md](IDE.md)) | kept running as a demo; no new work |
| [compiler/stdlib/](../compiler/stdlib/) | `std.math`, `novatorch.nn`, `novatorch.optim`, `novatorch.data`, `collections` | interpreter only for now: `nova-compile` does not resolve imports or compile classes yet |
| [compiler/benchmarks/](../compiler/benchmarks/) | Nova against C and Python | current |
| [examples/](../examples/) | Example programs | current |

## 9. Where to read more

| Topic | Document |
|---|---|
| The language | [SYNTAX.md](SYNTAX.md), [GRAMMAR.md](GRAMMAR.md), [ERRORS.md](ERRORS.md) |
| Design decisions and why | [DESIGN.md](DESIGN.md) |
| What comes next | [ROADMAP.md](ROADMAP.md) |
| Tensors and graphs | [GRAPH_IR.md](GRAPH_IR.md), [FUSION.md](FUSION.md), [MEMORY_BUDGETS.md](MEMORY_BUDGETS.md) |
| GPUs and parallelism | [KERNELS.md](KERNELS.md), [DISTRIBUTED.md](DISTRIBUTED.md) |
| Quantum | [QUANTUM.md](QUANTUM.md), [QUANTUM_MACHINE.md](QUANTUM_MACHINE.md) |
| Numbers | [BENCHMARKS.md](BENCHMARKS.md) |
| The web IDE | [IDE.md](IDE.md) |
| Setting up and releasing | [SETUP.md](SETUP.md), [GETTING_STARTED.md](GETTING_STARTED.md), [RELEASING.md](RELEASING.md), [DEPLOY.md](DEPLOY.md) |
