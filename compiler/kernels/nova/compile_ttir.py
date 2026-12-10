"""Compile Triton IR that Nova wrote (nova-compile --emit=ttir) with Triton's own compiler, no GPU needed.

    python compile_ttir.py add.ttir [--arch 80] [--dump DIR]

Triton parses the file with its dialects and takes it through Triton GPU IR and LLVM IR to PTX and a cubin, for
the GPU architecture given (sm_80, an A100, by default). Prints each kernel's PTX entry and the stages made; with
--dump, writes each stage to DIR. Exits non-zero if Triton rejects the IR. (docs/KERNELS.md)
"""
import argparse
import os
import sys

import triton
from triton.backends.compiler import GPUTarget


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("ttir")
    p.add_argument("--arch", type=int, default=80, help="the CUDA compute capability, 80 for an A100")
    p.add_argument("--dump", help="a directory to write each stage's IR to")
    a = p.parse_args()
    kernel = triton.compile(a.ttir, target=GPUTarget("cuda", a.arch, 32))
    entries = [line.split()[2].rstrip("(") for line in kernel.asm["ptx"].splitlines() if line.startswith(".visible .entry")]
    print("triton %s, sm_%d: %s; stages %s" % (triton.__version__, a.arch, ", ".join(entries), ", ".join(sorted(kernel.asm))))
    if a.dump:
        os.makedirs(a.dump, exist_ok=True)
        for stage, text in kernel.asm.items():
            mode = "wb" if isinstance(text, bytes) else "w"
            with open(os.path.join(a.dump, "kernel." + stage), mode) as f:
                f.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
