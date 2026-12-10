"""NovaLM's forward pass as Nova kernels, run on the CPU and checked against NovaLM (docs/KERNELS.md, L7).

    python llama_check.py --novalm PATH/novalm [--model m.nvw] [--tokens 5 17 9 ...]

The kernels of examples/kernels/llama.nova are compiled to Triton IR (nova-compile --emit=ttir) and run by
ttir_interp.py, in the order NovaLM's model.rs runs a token: embed, then per layer RMSNorm, the q, k and v
projections, RoPE, the key and value written into a paged pool (shuffled blocks, as NovaLM's cache), decode
attention over it, the output projection and the residual, RMSNorm, gate and up, SwiGLU, down and the residual;
then the final norm and the output layer. Each token's logits are compared with `novalm logits` on the same model:
the largest difference, and whether the next token (the argmax) is the same. Without --model, NovaLM's tiny random
model (novalm tiny) is used: small enough for CI, and its head dimension of 8 exercises the kernels' masks.
"""
import argparse
import json
import math
import os
import subprocess
import sys
import tempfile

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ttir_interp import F32, I32, Ptr, emit  # noqa: E402


def cdiv(a, b):
    return (a + b - 1) // b


class Llama:
    def __init__(self, nova_compile, source, weights_dir):
        names = ["embed", "rmsnorm", "matvec", "rope", "kv_store", "attend", "swiglu", "residual"]
        self.k = {n: emit(nova_compile, source, n) for n in names}
        self.c = json.load(open(os.path.join(weights_dir, "config.json")))
        self.w = lambda name: np.load(os.path.join(weights_dir, name + ".npy")).ravel()
        c = self.c
        self.hidden, self.layers = c["hidden_size"], c["num_hidden_layers"]
        self.heads, self.kv_heads = c["num_attention_heads"], c.get("num_key_value_heads", c["num_attention_heads"])
        self.hd = c.get("head_dim", self.hidden // self.heads)
        self.mlp, self.vocab = c["intermediate_size"], c["vocab_size"]
        self.eps, self.theta = F32(c.get("rms_norm_eps", 1e-5)), F32(c.get("rope_theta", 10000.0))
        self.tied = c.get("tie_word_embeddings", False)
        self.weights = {}

    def W(self, name):
        if name not in self.weights:
            self.weights[name] = Ptr(self.w(name).astype(F32), None)
        return self.weights[name]

    def run(self, name, args, grid):
        self.k[name].run(args, grid)

    def matvec(self, wname, x, rows, cols):
        y = np.zeros(rows, F32)
        self.run("matvec", [self.W(wname), Ptr(x, None), Ptr(y, None), I32(rows), I32(cols)], (cdiv(rows, 64), 1, 1))
        return y

    def norm(self, x, wname):
        out = np.zeros_like(x)
        self.run("rmsnorm", [Ptr(x, None), self.W(wname), Ptr(out, None), I32(x.size), self.eps], (1, 1, 1))
        return out

    def angles(self, pos):  # NovaLM's rope_angles, in f32
        half = self.hd // 2
        i = np.arange(half, dtype=F32)
        freq = F32(1) / np.power(self.theta, F32(2) * i / F32(self.hd))
        a = F32(pos) * freq
        return np.cos(a).astype(F32), np.sin(a).astype(F32)

    def logits(self, tokens):
        H, KV, D, L = self.heads, self.kv_heads, self.hd, self.layers
        kv_dim = KV * D
        blocks = cdiv(len(tokens), 16) + 2
        pool_k, pool_v = np.zeros(blocks * L * 16 * kv_dim, F32), np.zeros(blocks * L * 16 * kv_dim, F32)
        table = np.random.default_rng(3).permutation(blocks).astype(I32)  # one sequence, its blocks shuffled
        out = []
        for pos, token in enumerate(tokens):
            x = np.zeros(self.hidden, F32)
            self.run("embed", [self.W("model.embed_tokens.weight"), Ptr(x, None), I32(token), I32(self.hidden)],
                     (cdiv(self.hidden, 64), 1, 1))
            cos, sin = self.angles(pos)
            for l in range(L):
                p = "model.layers.%d." % l
                h = self.norm(x, p + "input_layernorm.weight")
                q = self.matvec(p + "self_attn.q_proj.weight", h, H * D, self.hidden)
                k = self.matvec(p + "self_attn.k_proj.weight", h, kv_dim, self.hidden)
                v = self.matvec(p + "self_attn.v_proj.weight", h, kv_dim, self.hidden)
                self.run("rope", [Ptr(q, None), Ptr(cos, None), Ptr(sin, None), I32(D)], (H, 1, 1))
                self.run("rope", [Ptr(k, None), Ptr(cos, None), Ptr(sin, None), I32(D)], (KV, 1, 1))
                self.run("kv_store", [Ptr(k, None), Ptr(v, None), Ptr(pool_k, None), Ptr(pool_v, None),
                                      I32(table[pos // 16]), I32(pos % 16), I32(l), I32(L), I32(kv_dim)],
                         (cdiv(kv_dim, 64), 1, 1))
                att = np.zeros(H * D, F32)
                self.run("attend", [Ptr(q, None), Ptr(pool_k, None), Ptr(pool_v, None), Ptr(table, None),
                                    Ptr(np.array([pos + 1], I32), None), Ptr(att, None), I32(pos + 1), I32(blocks),
                                    I32(l), I32(L), I32(H), I32(KV), I32(D), F32(1 / math.sqrt(D))], (1, H, 1))
                o = self.matvec(p + "self_attn.o_proj.weight", att, self.hidden, H * D)
                self.run("residual", [Ptr(x, None), Ptr(o, None), I32(self.hidden)], (cdiv(self.hidden, 64), 1, 1))
                h = self.norm(x, p + "post_attention_layernorm.weight")
                g = self.matvec(p + "mlp.gate_proj.weight", h, self.mlp, self.hidden)
                u = self.matvec(p + "mlp.up_proj.weight", h, self.mlp, self.hidden)
                a = np.zeros(self.mlp, F32)
                self.run("swiglu", [Ptr(g, None), Ptr(u, None), Ptr(a, None), I32(self.mlp)], (cdiv(self.mlp, 64), 1, 1))
                d = self.matvec(p + "mlp.down_proj.weight", a, self.hidden, self.mlp)
                self.run("residual", [Ptr(x, None), Ptr(d, None), I32(self.hidden)], (cdiv(self.hidden, 64), 1, 1))
            h = self.norm(x, "model.norm.weight")
            head = "model.embed_tokens.weight" if self.tied else "lm_head.weight"
            out.append(self.matvec(head, h, self.vocab, self.hidden))
        return out


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    root = os.path.join(here, "..", "..", "..")
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--novalm", required=True, help="NovaLM's command-line tool")
    p.add_argument("--nova-compile", default=os.path.join(root, "build", "mlir", "bin", "nova-compile"))
    p.add_argument("--model", help="a weights file (.nvw); NovaLM's tiny model if none")
    p.add_argument("--tokens", type=int, nargs="+", default=[5, 17, 9, 200, 33, 33, 101, 7])
    p.add_argument("--tolerance", type=float, default=1e-4, help="relative to the logits' largest magnitude")
    a = p.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        model = a.model
        if not model:
            model = os.path.join(tmp, "tiny.nvw")
            subprocess.run([a.novalm, "tiny", model], check=True, capture_output=True)
        dump = os.path.join(tmp, "weights")
        subprocess.run([a.novalm, "dump", model, dump], check=True, capture_output=True)
        ref = subprocess.run([a.novalm, "logits", model] + [str(t) for t in a.tokens], check=True,
                             capture_output=True, text=True).stdout.split("\n")
        ref = [np.array([float(x) for x in line.split()], F32) for line in ref if line.strip()]
        llama = Llama(a.nova_compile, os.path.join(root, "examples", "kernels", "llama.nova"), dump)
        got = llama.logits(a.tokens)
    worst, same = 0.0, 0
    for pos, (g, r) in enumerate(zip(got, ref)):
        err = float(np.max(np.abs(g - r)) / np.max(np.abs(r)))
        worst = max(worst, err)
        same += int(np.argmax(g) == np.argmax(r))
    name = os.path.basename(a.model) if a.model else "NovaLM's tiny model"
    print("%s (%d layers, hidden %d, %d heads on %d KV heads of %d): %d tokens" %
          (name, llama.layers, llama.hidden, llama.heads, llama.kv_heads, llama.hd, len(a.tokens)))
    print("largest difference from NovaLM's logits, relative: %.2e (within %.0e)" % (worst, a.tolerance))
    print("the same next token at %d of %d positions" % (same, len(a.tokens)))
    ok = worst <= a.tolerance and same == len(a.tokens)
    print("ok" if ok else "FAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
