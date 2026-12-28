"""Writes the graph programs bench.sh times (docs/GRAPH_IR.md, R4): product.mlir, silu(A @ B + bias) at a size given, and
layer.mlir, one Llama decoder layer at a realistic size (128 positions, width 512, 8 query heads sharing 4 key/value
heads of 64, an MLP of 1024), the layer of test/Run/Inputs/llama_layer.py. Their inputs are made at run time, from the
clock times 0, so no compiler can fold them away; each prints its seconds, then the bits of a checksum of its whole
output, which every way of compiling it must give the same.

    python gen_bench.py [N]
"""
import os, sys
here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, "..", "..", "test", "Run", "Inputs", "llama_layer.py")).read()
V, D, H, KV, DH, F, S = 1000, 512, 8, 4, 64, 1024, 128
ns = {}
code = src.split('LAYER = f"""')[1].split('"""')[0]
def t(*shape): return "tensor<" + "x".join(str(n) for n in shape) + "xf32>"
layer = eval('f"""' + code + '"""', {'V': V, 'D': D, 'H': H, 'KV': KV, 'DH': DH, 'F': F, 'S': S, 't': t})
def gen(name, shape, mul, add, scale, offset=0.0, ints=False):
    idx = ", ".join(f"%i{k}" for k in range(len(shape)))
    args = ", ".join(f"%i{k}: index" for k in range(len(shape)))
    body = [f"    %{name} = tensor.generate {{", f"    ^bb0({args}):"]
    acc = None
    for k in range(len(shape)):
        body.append(f"        %{name}_x{k} = arith.index_cast %i{k} : index to i64")
        body.append(f"        %{name}_m{k} = arith.constant {mul * (k + 1) + 3 * k} : i64")
        body.append(f"        %{name}_p{k} = arith.muli %{name}_x{k}, %{name}_m{k} : i64")
        if acc is None: acc = f"%{name}_p{k}"
        else:
            body.append(f"        %{name}_s{k} = arith.addi {acc}, %{name}_p{k} : i64"); acc = f"%{name}_s{k}"
    body.append(f"        %{name}_c = arith.constant {add} : i64")
    body.append(f"        %{name}_w = arith.remsi {acc}, %{name}_c : i64")
    if ints:
        body.append(f"        tensor.yield %{name}_w : i64")
        body.append(f"    }} : tensor<{'x'.join(map(str, shape))}xi64>")
        return "\n".join(body)
    body.append(f"        %{name}_f = arith.sitofp %{name}_w : i64 to f32")
    body.append(f"        %{name}_k = arith.constant {scale} : f32")
    body.append(f"        %{name}_o = arith.constant {offset} : f32")
    body.append(f"        %{name}_v = arith.mulf %{name}_f, %{name}_k : f32")
    body.append(f"        %{name}_e = arith.addf %{name}_v, %{name}_o : f32")
    body.append(f"        %{name}_r = arith.addf %{name}_e, %zero_f : f32")
    body.append(f"        tensor.yield %{name}_r : f32")
    body.append(f"    }} : {t(*shape)}")
    return "\n".join(body)
PRODUCT = r'''func.func private @rtclock() -> f64
func.func private @printF64(f64)
func.func private @printF32(f32)
func.func private @printNewline()
func.func private @printI64(i64)

func.func @step(%a: tensor<512x512xf32>, %b: tensor<512x512xf32>, %bias: tensor<1x512xf32>) -> tensor<512x512xf32> {
    %p = graph.matmul %a, %b : tensor<512x512xf32>, tensor<512x512xf32>
    %bb = graph.broadcast %bias : tensor<1x512xf32> -> tensor<512x512xf32>
    %s = graph.add %p, %bb : tensor<512x512xf32>, tensor<512x512xf32>
    %y = graph.silu %s : tensor<512x512xf32>
    return %y : tensor<512x512xf32>
}

func.func @main() {
    // inputs made at run time, so nothing can fold them: the clock times 0 is 0, and no compiler may assume it
    %clock = call @rtclock() : () -> f64
    %zero = arith.constant 0.0 : f64
    %c = arith.mulf %clock, %zero : f64
    %cf = arith.truncf %c : f64 to f32
    %ka = arith.constant 0.01 : f32
    %kb = arith.constant 0.02 : f32
    %kbias = arith.constant 0.5 : f32
    %va = arith.addf %cf, %ka : f32
    %vb = arith.addf %cf, %kb : f32
    %vbias = arith.addf %cf, %kbias : f32
    %a = tensor.generate {
    ^bb0(%i: index, %j: index):
        %ii = arith.index_cast %i : index to i64
        %jj = arith.index_cast %j : index to i64
        %m7 = arith.constant 7 : i64
        %m3 = arith.constant 3 : i64
        %p = arith.muli %ii, %m7 : i64
        %q = arith.muli %jj, %m3 : i64
        %r = arith.addi %p, %q : i64
        %m17 = arith.constant 17 : i64
        %w = arith.remsi %r, %m17 : i64
        %wf = arith.sitofp %w : i64 to f32
        %scale = arith.constant 0.001 : f32
        %ws = arith.mulf %wf, %scale : f32
        %e = arith.addf %ws, %cf : f32
        tensor.yield %e : f32
    } : tensor<512x512xf32>
    %b = tensor.generate {
    ^bb0(%i: index, %j: index):
        %ii = arith.index_cast %i : index to i64
        %jj = arith.index_cast %j : index to i64
        %m7 = arith.constant 5 : i64
        %m3 = arith.constant 11 : i64
        %p = arith.muli %ii, %m7 : i64
        %q = arith.muli %jj, %m3 : i64
        %r = arith.addi %p, %q : i64
        %m17 = arith.constant 17 : i64
        %w = arith.remsi %r, %m17 : i64
        %wf = arith.sitofp %w : i64 to f32
        %scale = arith.constant 0.002 : f32
        %ws = arith.mulf %wf, %scale : f32
        %e = arith.addf %ws, %cf : f32
        tensor.yield %e : f32
    } : tensor<512x512xf32>
    %bias = tensor.generate {
    ^bb0(%i: index, %j: index):
        %ii = arith.index_cast %i : index to i64
        %jj = arith.index_cast %j : index to i64
        %m7 = arith.constant 1 : i64
        %m3 = arith.constant 1 : i64
        %p = arith.muli %ii, %m7 : i64
        %q = arith.muli %jj, %m3 : i64
        %r = arith.addi %p, %q : i64
        %m17 = arith.constant 17 : i64
        %w = arith.remsi %r, %m17 : i64
        %wf = arith.sitofp %w : i64 to f32
        %scale = arith.constant 0.03 : f32
        %ws = arith.mulf %wf, %scale : f32
        %e = arith.addf %ws, %cf : f32
        tensor.yield %e : f32
    } : tensor<1x512xf32>
    %t0 = call @rtclock() : () -> f64
    %y = call @step(%a, %b, %bias) : (tensor<512x512xf32>, tensor<512x512xf32>, tensor<1x512xf32>) -> tensor<512x512xf32>
    %t1 = call @rtclock() : () -> f64
    %dt = arith.subf %t1, %t0 : f64
    call @printF64(%dt) : (f64) -> ()
    call @printNewline() : () -> ()
    %rows = graph.reduce_sum %y along 1 : tensor<512x512xf32>
    %all = graph.reduce_sum %rows along 0 : tensor<512x1xf32>
    %c0 = arith.constant 0 : index
    %v = tensor.extract %all[%c0, %c0] : tensor<1x1xf32>
    %vbits = arith.bitcast %v : f32 to i32
    %vbx = arith.extui %vbits : i32 to i64
    call @printI64(%vbx) : (i64) -> ()
    call @printNewline() : () -> ()
    return
}
'''

inputs = [("ids", (S,), 7, V, 0, 0, True), ("embed", (V, D), 7, 101, 1/256, -0.2), ("g1", (D,), 3, 17, 1/64, 0.8),
          ("wq", (D, H*DH), 5, 101, 1/1024, -0.05), ("wk", (D, KV*DH), 11, 101, 1/1024, -0.05),
          ("wv", (D, KV*DH), 13, 101, 1/1024, -0.05), ("wo", (H*DH, D), 17, 101, 1/1024, -0.05),
          ("g2", (D,), 5, 17, 1/64, 0.8), ("w1", (D, F), 19, 101, 1/1024, -0.05), ("w3", (D, F), 23, 101, 1/1024, -0.05),
          ("w2", (F, D), 29, 101, 1/1024, -0.05), ("cos", (S, DH), 31, 97, 1/97, 0.0), ("sin", (S, DH), 37, 97, 1/97, 0.0)]
main = ["func.func private @rtclock() -> f64", "func.func private @printF64(f64)", "func.func private @printI64(i64)",
        "func.func private @printNewline()", layer, "func.func @main() {",
        "    %clock = call @rtclock() : () -> f64", "    %zero_d = arith.constant 0.0 : f64",
        "    %zero_m = arith.mulf %clock, %zero_d : f64", "    %zero_f = arith.truncf %zero_m : f64 to f32"]
for name, shape, mul, add, scale, offset, *ints in inputs: main.append(gen(name, shape, mul, add, scale, offset, bool(ints and ints[0])))
mask = f'''    %mask = tensor.generate {{
    ^bb0(%m0: index, %m1: index, %m2: index):
        %later = arith.cmpi ugt, %m2, %m1 : index
        %big = arith.constant -1.0e9 : f32
        %none = arith.constant 0.0 : f32
        %mv = arith.select %later, %big, %none : f32
        tensor.yield %mv : f32
    }} : {t(1, S, S)}'''
main.append(mask)
names = [n for n, *_ in inputs] + ["mask"]
types = [f"tensor<{S}xi64>"] + [t(*s) for _, s, *_ in inputs[1:]] + [t(1, S, S)]
call = f"call @layer({', '.join('%' + n for n in names)}) : ({', '.join(types)}) -> {t(S, D)}"
main += ["    %t0 = call @rtclock() : () -> f64", f"    %out = {call}", "    %t1 = call @rtclock() : () -> f64",
         "    %dt = arith.subf %t1, %t0 : f64", "    call @printF64(%dt) : (f64) -> ()", "    call @printNewline() : () -> ()",
         f"    %rows = graph.reduce_sum %out along 1 : {t(S, D)}", f"    %all = graph.reduce_sum %rows along 0 : {t(S, 1)}",
         "    %c0 = arith.constant 0 : index", f"    %v = tensor.extract %all[%c0, %c0] : {t(1, 1)}",
         "    %vb = arith.bitcast %v : f32 to i32", "    %vx = arith.extui %vb : i32 to i64",
         "    call @printI64(%vx) : (i64) -> ()", "    call @printNewline() : () -> ()", "    return", "}"]
open(os.path.join(here, "layer.mlir"), "w", newline="\n").write("\n".join(main) + "\n")
N = int(sys.argv[1]) if len(sys.argv) > 1 else 1024
open(os.path.join(here, "product.mlir"), "w", newline="\n").write(PRODUCT.replace("512", str(N)))
