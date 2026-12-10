"""Run a Nova kernel on a GPU (SOL): Triton IR from nova-compile --emit=ttir, compiled by Triton, launched on PyTorch
tensors, checked against PyTorch and timed.

    nova-compile examples/kernels/add.nova --emit=ttir -o add.ttir
    python run_kernel.py add.ttir add [--size N]

Each kernel Nova has so far has an entry below: how to make its inputs, its launch grid, and what PyTorch computes
for it. (docs/KERNELS.md)
"""
import argparse
import sys

import torch
import triton
from triton.testing import do_bench


def add_case(n):
    x, y = torch.rand(n, device="cuda"), torch.rand(n, device="cuda")
    out = torch.empty_like(x)
    return {
        "args": (x, y, out, n),
        "grid": (triton.cdiv(n, 1024), 1, 1),
        "result": out,
        "reference": lambda: x + y,
        "bytes": 3 * n * 4,  # two reads and a write of n floats
    }


CASES = {"add": add_case}


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("ttir")
    p.add_argument("kernel", choices=sorted(CASES))
    p.add_argument("--size", type=int, default=1 << 26)
    a = p.parse_args()
    compiled = triton.compile(a.ttir)
    case = CASES[a.kernel](a.size)
    launch = lambda: compiled[case["grid"]](*case["args"])
    launch()
    torch.cuda.synchronize()
    expected = case["reference"]()
    if not torch.allclose(case["result"], expected):
        print("MISMATCH: largest difference %g" % (case["result"] - expected).abs().max().item())
        return 1
    nova_ms = do_bench(launch)
    torch_ms = do_bench(case["reference"])
    gbs = lambda ms: case["bytes"] / ms / 1e6
    print("%s, %d elements on %s: matches PyTorch" % (a.kernel, a.size, torch.cuda.get_device_name()))
    print("  Nova kernel: %.3f ms, %.0f GB/s" % (nova_ms, gbs(nova_ms)))
    print("  PyTorch:     %.3f ms, %.0f GB/s" % (torch_ms, gbs(torch_ms)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
