"""R4's differential test (docs/GRAPH_IR.md): random Nova programs, each compiled five ways, must print the same bits.

Each program fills matrices of sizes chosen to stress the tiles (1, a few, just under, at and just over 32, and more),
then computes random chains of the operations --graph captures: products, element-wise arithmetic with bias rows on
either side, relu, sigmoid, tanh, scaling, transposes, row sums, division, and sometimes training steps (mse_loss,
backward, adam_step) and a write between graphs. Every result is printed.

The ways: as written (Nova's runtime, no graphs), --graph --graph-runtime (graphs on the runtime), and --graph with
tiles of 32, of 7 and none (graphs compiled to loops). They run with NOVA_EXACT, which prints every float exactly, in
hexadecimal, so equal text is equal bits; and with NOVA_MEMORY, so a tensor left unfreed is an error too. The test also
counts the graphs compiled to loops: a run in which none were would compare nothing.

    python differential.py --nova-compile PATH --work DIR [--seed 1] [--programs 12]

prints one line per program and a summary, and exits 1 at the first difference, naming the program (kept in DIR), the
way, the line and element, both values and how many units in the last place (ulps) apart they are.
"""

import argparse
import concurrent.futures
import os
import random
import re
import struct
import subprocess
import sys

SIZES = [1, 2, 5, 7, 31, 32, 33, 40, 64, 70]

WAYS = [
    ("plain", []),
    ("runtime", ["--graph", "--graph-runtime"]),
    ("tile32", ["--graph"]),
    ("tile7", ["--graph", "--graph-tile=7"]),
    ("whole", ["--graph", "--graph-tile=0"]),
]

FILL = """# Numbers between -0.5 and 0.5, the same every run
def fill(int rows, int cols, double start) -> Tensor:
    Tensor t = zeros(rows, cols)
    double a = start
    for (int i = 0; i < rows; i += 1):
        for (int j = 0; j < cols; j += 1):
            a = a + 0.3719
            if (a > 1.0):
                a = a - 1.0
            t[i, j] = a - 0.5
    return t
"""


class Program:
    """A random program: tensors by name with their shapes, and the lines of its body"""

    def __init__(self, rng):
        self.rng = rng
        self.shapes = {}
        self.lines = []
        self.fills = 0

    def name(self):
        return "t%d" % len(self.shapes)

    def fill(self, rows, cols):
        self.fills += 1
        t = self.name()
        start = round(0.05 + 0.07 * self.fills, 2)
        self.lines.append("Tensor %s = fill(%d, %d, %s)" % (t, rows, cols, start))
        self.shapes[t] = (rows, cols)
        return t

    def let(self, expr, shape):
        t = self.name()
        self.lines.append("Tensor %s = %s" % (t, expr))
        self.shapes[t] = shape
        return t

    def pick(self, want=None):
        names = [t for t, s in self.shapes.items() if want is None or s == want]
        return self.rng.choice(names) if names else None

    def step(self):
        """One more operation on what is there"""
        rng = self.rng
        x = self.pick()
        r, c = self.shapes[x]
        kind = rng.choice(["matmul", "matmul", "binary", "binary", "row", "unary", "unary", "transpose", "sum", "div"])
        if kind == "matmul":
            d = rng.choice(SIZES)
            w = self.pick((c, d)) or self.fill(c, d)
            return self.let("%s @ %s" % (x, w), (r, d))
        if kind == "binary":
            y = self.pick((r, c)) or self.fill(r, c)
            return self.let("%s %s %s" % (x, rng.choice("+-*"), y), (r, c))
        if kind == "row":  # a bias row: on the right of + or -, on the left of +, as Nova repeats one
            b = self.pick((1, c)) or self.fill(1, c)
            if rng.random() < 0.5:
                return self.let("%s %s %s" % (x, rng.choice("+-"), b), (r, c))
            return self.let("%s + %s" % (b, x), (r, c))  # on the left, only +
        if kind == "unary":  # numbers not exact in binary, so a different way of scaling shows
            f = rng.choice(["relu(%s)", "sigmoid(%s)", "tanh_t(%s)", "%s * 0.3", "%s * 1.7", "%s + 0.1"])
            return self.let(f % x, (r, c))
        if kind == "transpose":
            return self.let("%s.T" % x, (c, r))
        if kind == "sum":
            return self.let("tensor_sum_rows(%s)" % x, (1, c))
        y = self.pick((r, c)) or self.fill(r, c)  # a divisor between 1 and 2
        return self.let("%s / (sigmoid(%s) + 1.0)" % (x, y), (r, c))


def program(rng):
    """The text of one random program"""
    p = Program(rng)
    rows, cols = rng.choice(SIZES), rng.choice(SIZES)
    p.fill(rows, cols)
    made = [p.step() for _ in range(rng.randint(3, 8))]
    body = list(p.lines)
    for t in made:
        body.append("print(%s)" % t)
    if rng.random() < 0.4:  # a write, then a graph that reads what was written
        x = made[-1]
        body.append("%s[0, 0] = 3.0" % x)
        body.append("print(relu(%s) * 2.0)" % x)
    if rng.random() < 0.5:  # training steps: the backward pass is captured too
        n, k, m = rng.choice(SIZES), rng.choice(SIZES), rng.choice([1, 2, 3])
        body += [
            "Tensor x = fill(%d, %d, 0.11)" % (n, k),
            "Tensor w1 = fill(%d, %d, 0.21)" % (k, m + 3),
            "Tensor b1 = fill(1, %d, 0.31)" % (m + 3),
            "Tensor w2 = fill(%d, %d, 0.41)" % (m + 3, m),
            "Tensor y = fill(%d, %d, 0.51)" % (n, m),
            "requires_grad(w1)",
            "requires_grad(w2)",
            "for (int step = 0; step < 2; step += 1):",
            "    Tensor h = tanh_t(x @ w1 + b1)",
            "    Tensor out = sigmoid(h @ w2)",
            "    Tensor loss = mse_loss(out, y)",
            "    backward(loss)",
            "    print(loss[0, 0])",
            "    adam_step(w1, 0.01)",
            "    adam_step(w2, 0.01)",
            "print(w1)",
            "print(w2)",
        ]
    return FILL + "\nignite:\n" + "".join("    %s\n" % line for line in body)


def run(cmd, env=None):
    return subprocess.run(cmd, capture_output=True, text=True, env=env, timeout=300)


def ulps(a, b):
    """How many doubles apart two values are, or None if either is not a float"""
    try:
        x, y = float.fromhex(a), float.fromhex(b)
    except ValueError:
        return None

    def ordered(v):
        n = struct.unpack("<q", struct.pack("<d", v))[0]
        return n if n >= 0 else -(n & 0x7FFFFFFFFFFFFFFF)

    return abs(ordered(x) - ordered(y))


def first_difference(want, got):
    """Where two outputs first differ: the line, the element on it, and both values"""
    for line, (w, g) in enumerate(zip(want.splitlines(), got.splitlines()), 1):
        if w == g:
            continue
        ws, gs = re.findall(r"[^\s,\[\]]+", w), re.findall(r"[^\s,\[\]]+", g)
        for k, (a, b) in enumerate(zip(ws, gs)):
            if a != b:
                return line, k, a, b
        return line, None, w, g
    return len(want.splitlines()) + 1, None, "(%d lines)" % len(want.splitlines()), "(%d lines)" % len(got.splitlines())


def check(nova_compile, work, k, text):
    """Compiles and runs one program every way; an error message, or None, and the graphs compiled to loops"""
    source = os.path.join(work, "p%d.nova" % k)
    with open(source, "w") as f:
        f.write(text)
    env = dict(os.environ, NOVA_EXACT="1", NOVA_MEMORY="1")
    outputs = {}
    for way, flags in WAYS:
        binary = os.path.join(work, "p%d.%s" % (k, way))
        compiled = run([nova_compile, source, "-o", binary] + flags)
        if compiled.returncode != 0:
            return "%s: %s does not compile:\n%s" % (source, way, compiled.stderr), 0
        ran = run([binary], env)
        if ran.returncode != 0:
            return "%s: %s fails:\n%s" % (source, way, ran.stderr), 0
        if " 0 never freed" not in ran.stderr:
            return "%s: %s leaves tensors unfreed: %s" % (source, way, ran.stderr.strip()), 0
        outputs[way] = ran.stdout
    for way, _ in WAYS[1:]:
        if outputs[way] != outputs["plain"]:
            line, element, a, b = first_difference(outputs["plain"], outputs[way])
            where = "line %d" % line + ("" if element is None else ", element %d" % element)
            apart = ulps(a, b)
            ulp = "" if apart is None else " (%d ulps apart)" % apart
            return "%s: %s differs from plain at %s: %s, not %s%s" % (source, way, where, b, a, ulp), 0
    llvm = run([nova_compile, source, "--graph", "--emit=llvm-dialect"])
    return None, len(re.findall(r"llvm\.func @nova_graph", llvm.stdout))


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--nova-compile", required=True)
    parser.add_argument("--work", required=True)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--programs", type=int, default=12)
    args = parser.parse_args()
    os.makedirs(args.work, exist_ok=True)
    rng = random.Random(args.seed)
    texts = [program(rng) for _ in range(args.programs)]
    graphs = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(lambda k: check(args.nova_compile, args.work, k, texts[k]), range(len(texts))))
    for k, (error, compiled) in enumerate(results):
        if error:
            print("program %d: %s" % (k, error))
            return 1
        print("program %d: the same bits five ways, %d graphs compiled to loops" % (k, compiled))
        graphs += compiled
    if graphs == 0:
        print("no graph was compiled to loops: nothing was compared")
        return 1
    summary = "%d programs, %d ways each, %d graphs compiled to loops: every bit the same"
    print(summary % (len(texts), len(WAYS), graphs))
    return 0


if __name__ == "__main__":
    sys.exit(main())
