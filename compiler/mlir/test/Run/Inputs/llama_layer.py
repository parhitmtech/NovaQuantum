"""Writes ../graph-llama-layer.mlir: one Llama decoder layer in the graph dialect (docs/GRAPH_IR.md, R3), with its
inputs and the output numpy computes for them in double precision, the way Hugging Face's LlamaDecoderLayer does.

    python llama_layer.py

The test runs the layer in f32 through --graph-decompose, --convert-graph-to-linalg and MLIR's lowering, and checks
that no element is further than 1e-5 from numpy's. Every input is a multiple of 1/128, or rounded to f32 before numpy
uses it, so both sides start from the same numbers. Only numpy is needed, and only to write the file: the test itself
runs without Python.
"""

import os

import numpy as np

V, D, H, KV, DH, F, S = 32, 16, 4, 2, 4, 32, 5  # vocabulary, width, heads, key/value heads, head size, MLP, positions
EPS, THETA = 1e-5, 10000.0


def numbers(shape, seed):
    """Multiples of 1/128 between -0.39 and 0.39, the same every run"""
    n = int(np.prod(shape))
    k = (np.arange(n) * 37 + seed * 11) % 101 - 50
    return (k / 128.0).reshape(shape)


def f32(a):
    return np.asarray(a, dtype=np.float32).astype(np.float64)


ids = np.array([3, 17, 0, 31, 8])
embed = numbers((V, D), 1)
g1, g2 = 1.0 + numbers((D,), 2), 1.0 + numbers((D,), 3)
wq, wk, wv, wo = numbers((D, H * DH), 4), numbers((D, KV * DH), 5), numbers((D, KV * DH), 6), numbers((H * DH, D), 7)
w1, w3, w2 = numbers((D, F), 8), numbers((D, F), 9), numbers((F, D), 10)
inv = 1.0 / THETA ** (np.arange(0, DH, 2) / DH)
angles = np.outer(np.arange(S), inv)
angles = np.concatenate([angles, angles], axis=1)
cos, sin = f32(np.cos(angles)), f32(np.sin(angles))
mask = np.triu(np.full((S, S), -1e9), 1)[None]


def rms_norm(x, w):
    return w * (x / np.sqrt((x * x).mean(-1, keepdims=True) + EPS))


def rope(x):
    half = x.shape[-1] // 2
    rotated = np.concatenate([-x[..., half:], x[..., :half]], axis=-1)
    return x * cos + rotated * sin


def layer():
    h = embed[ids]
    x = rms_norm(h, g1)
    q = (x @ wq).reshape(S, H, DH).transpose(1, 0, 2)
    k = (x @ wk).reshape(S, KV, DH).transpose(1, 0, 2)
    v = (x @ wv).reshape(S, KV, DH).transpose(1, 0, 2)
    q, k = rope(q), rope(k)
    k, v = np.repeat(k, H // KV, axis=0), np.repeat(v, H // KV, axis=0)  # each key/value head serves H / KV heads
    scores = q @ k.transpose(0, 2, 1) * DH**-0.5 + mask
    p = np.exp(scores - scores.max(-1, keepdims=True))
    p = p / p.sum(-1, keepdims=True)
    o = (p @ v).transpose(1, 0, 2).reshape(S, H * DH)
    h = h + o @ wo
    y = rms_norm(h, g2)
    u = y @ w1
    return h + ((u / (1.0 + np.exp(-u))) * (y @ w3)) @ w2


def dense(a, element="f32"):
    a = np.asarray(a)
    shape = "x".join(str(n) for n in a.shape)
    if element == "i64":
        body = ", ".join(str(int(v)) for v in a.ravel())
        return f"dense<[{body}]> : tensor<{shape}xi64>"
    flat = ", ".join(repr(float(np.float32(v))) for v in a.ravel())
    return f"dense<{nested(a.shape, flat.split(', '))}> : tensor<{shape}x{element}>"


def nested(shape, items):
    if len(shape) == 1:
        return "[" + ", ".join(items) + "]"
    step = len(items) // shape[0]
    return "[" + ", ".join(nested(shape[1:], items[i * step : (i + 1) * step]) for i in range(shape[0])) + "]"


def t(*shape):
    return "tensor<" + "x".join(str(n) for n in shape) + "xf32>"


LAYER = f"""
// One decoder layer: attention with grouped-query heads and rotary positions, then a SwiGLU MLP, each after an
// RMSNorm and added back to its input
func.func @layer(%ids: tensor<{S}xi64>, %embed: {t(V, D)}, %g1: {t(D)}, %wq: {t(D, H * DH)}, %wk: {t(D, KV * DH)},
                 %wv: {t(D, KV * DH)}, %wo: {t(H * DH, D)}, %g2: {t(D)}, %w1: {t(D, F)}, %w3: {t(D, F)},
                 %w2: {t(F, D)}, %cos: {t(S, DH)}, %sin: {t(S, DH)}, %mask: {t(1, S, S)}) -> {t(S, D)} {{
    %h = graph.gather %embed[%ids] : {t(V, D)}, tensor<{S}xi64>
    %x = graph.rms_norm %h, %g1 eps 1.0e-05 : {t(S, D)}, {t(D)}
    // queries: a head of {DH} for each of {H}, and keys and values for {KV}
    %q = graph.matmul %x, %wq : {t(S, D)}, {t(D, H * DH)}
    %q3 = graph.reshape %q : {t(S, H * DH)} -> {t(S, H, DH)}
    %qh = graph.permute %q3 [1, 0, 2] : {t(S, H, DH)}
    %k = graph.matmul %x, %wk : {t(S, D)}, {t(D, KV * DH)}
    %k3 = graph.reshape %k : {t(S, KV * DH)} -> {t(S, KV, DH)}
    %kh = graph.permute %k3 [1, 0, 2] : {t(S, KV, DH)}
    %v = graph.matmul %x, %wv : {t(S, D)}, {t(D, KV * DH)}
    %v3 = graph.reshape %v : {t(S, KV * DH)} -> {t(S, KV, DH)}
    %vh = graph.permute %v3 [1, 0, 2] : {t(S, KV, DH)}
    %qr = graph.rope %qh, %cos, %sin : {t(H, S, DH)}, {t(S, DH)}, {t(S, DH)}
    %kr = graph.rope %kh, %cos, %sin : {t(KV, S, DH)}, {t(S, DH)}, {t(S, DH)}
    // each key and value head serves {H // KV} query heads: repeated, as Hugging Face's repeat_kv does
    %k4 = graph.reshape %kr : {t(KV, S, DH)} -> {t(KV, 1, S, DH)}
    %kb = graph.broadcast %k4 : {t(KV, 1, S, DH)} -> {t(KV, H // KV, S, DH)}
    %kf = graph.reshape %kb : {t(KV, H // KV, S, DH)} -> {t(H, S, DH)}
    %v4 = graph.reshape %vh : {t(KV, S, DH)} -> {t(KV, 1, S, DH)}
    %vb = graph.broadcast %v4 : {t(KV, 1, S, DH)} -> {t(KV, H // KV, S, DH)}
    %vf = graph.reshape %vb : {t(KV, H // KV, S, DH)} -> {t(H, S, DH)}
    // scores, scaled by 1 / sqrt({DH}), the later positions masked, then softmax over the keys
    %kt = graph.permute %kf [0, 2, 1] : {t(H, S, DH)}
    %scores = graph.matmul %qr, %kt : {t(H, S, DH)}, {t(H, DH, S)}
    %scale = arith.constant {DH ** -0.5} : f32
    %scaled = graph.mul_scalar %scores, %scale : {t(H, S, S)}
    %masks = graph.broadcast %mask : {t(1, S, S)} -> {t(H, S, S)}
    %masked = graph.add %scaled, %masks : {t(H, S, S)}, {t(H, S, S)}
    %p = graph.softmax %masked along 2 : {t(H, S, S)}
    %o = graph.matmul %p, %vf : {t(H, S, S)}, {t(H, S, DH)}
    %os = graph.permute %o [1, 0, 2] : {t(H, S, DH)}
    %of = graph.reshape %os : {t(S, H, DH)} -> {t(S, H * DH)}
    %a = graph.matmul %of, %wo : {t(S, H * DH)}, {t(H * DH, D)}
    %h2 = graph.add %h, %a : {t(S, D)}, {t(S, D)}
    // the MLP: silu(y w1) * (y w3), then w2
    %y = graph.rms_norm %h2, %g2 eps 1.0e-05 : {t(S, D)}, {t(D)}
    %u = graph.matmul %y, %w1 : {t(S, D)}, {t(D, F)}
    %gate = graph.silu %u : {t(S, F)}
    %up = graph.matmul %y, %w3 : {t(S, D)}, {t(D, F)}
    %both = graph.mul %gate, %up : {t(S, F)}, {t(S, F)}
    %m = graph.matmul %both, %w2 : {t(S, F)}, {t(F, D)}
    %out = graph.add %h2, %m : {t(S, D)}, {t(S, D)}
    return %out : {t(S, D)}
}}
"""


def main():
    want = layer()
    inputs = [
        ("ids", dense(ids, "i64")), ("embed", dense(embed)), ("g1", dense(g1)), ("wq", dense(wq)), ("wk", dense(wk)),
        ("wv", dense(wv)), ("wo", dense(wo)), ("g2", dense(g2)), ("w1", dense(w1)), ("w3", dense(w3)),
        ("w2", dense(w2)), ("cos", dense(cos)), ("sin", dense(sin)), ("mask", dense(mask)),
    ]
    lines = [
        "// One Llama decoder layer in the graph dialect (docs/GRAPH_IR.md, R3), run in f32 through linalg, against",
        "// numpy's double-precision result. Written by Inputs/llama_layer.py: change that, not this.",
        "// RUN: nova-opt %s --graph-decompose --convert-graph-to-linalg | %graph_to_llvm | %graph_run | FileCheck %s",
        "// fused (R4), and fused and tiled: tiles of 2 cut every loop of this small layer, tiles of 32 none, the same:",
        "// RUN: nova-opt %s --graph-decompose --convert-graph-to-linalg --graph-fuse | %graph_to_llvm | %graph_run \\",
        "// RUN:   | FileCheck %s",
        "// RUN: nova-opt %s %graph_tile=2 | %graph_to_llvm | %graph_run | FileCheck %s",
        "// RUN: nova-opt %s %graph_tile=32 | %graph_to_llvm | %graph_run | FileCheck %s",
        "// The largest squared difference, then 1 if it is under 1e-10 (every element within 1e-5):",
        "// CHECK: {{^[0-9.e+-]+$}}",
        "// CHECK-NEXT: {{^1$}}",
        "func.func private @printF32(f32)",
        "func.func private @printI64(i64)",
        "func.func private @printNewline()",
        LAYER,
        "func.func @main() {",
    ]
    for name, value in inputs:
        lines.append(f"    %{name} = arith.constant {value}")
    lines += [
        f"    %want = arith.constant {dense(want)}",
        "    %got = call @layer(" + ", ".join("%" + n for n, _ in inputs) + ") : ("
        + ", ".join(v.split(" : ")[1] for _, v in inputs) + f") -> {t(S, D)}",
        "    // the largest squared difference",
        f"    %d = graph.sub %got, %want : {t(S, D)}, {t(S, D)}",
        f"    %sq = graph.mul %d, %d : {t(S, D)}, {t(S, D)}",
        f"    %rows = graph.reduce_max %sq along 1 : {t(S, D)}",
        f"    %all = graph.reduce_max %rows along 0 : {t(S, 1)}",
        "    %c0 = arith.constant 0 : index",
        f"    %largest = tensor.extract %all[%c0, %c0] : {t(1, 1)}",
        "    %bound = arith.constant 1.0e-10 : f32",
        "    %ok = arith.cmpf olt, %largest, %bound : f32",
        "    %flag = arith.extui %ok : i1 to i64",
        "    call @printF32(%largest) : (f32) -> ()",
        "    call @printNewline() : () -> ()",
        "    call @printI64(%flag) : (i64) -> ()",
        "    call @printNewline() : () -> ()",
        "    return",
        "}",
    ]
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "graph-llama-layer.mlir")
    with open(path, "w", newline="\n") as out:
        out.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
