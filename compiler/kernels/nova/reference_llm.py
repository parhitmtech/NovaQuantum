"""Hugging Face transformers decoding SmolLM2-135M on the same GPU: the reference for NovaLM's Nova kernels (L7).

    python reference_llm.py [--model HuggingFaceTB/SmolLM2-135M or a local directory] [--tokens 64]

The same prompt and greedy decoding as `novalm gpu-check`, in f32 and in bf16, each two ways: transformers as most
people run it (eager PyTorch, a dynamic KV cache), and its fastest documented single-sequence path (a static KV
cache and torch.compile with CUDA graphs, mode="reduce-overhead", graph breaks allowed). The rate is per decoding
step, from the difference of generating N tokens and 1 token, so the prompt's prefill is not counted. NovaLM feeds
its prompt one step at a time, each costing a decoding step, so its tokens/s is per step too. Each configuration's
text is printed, to compare with gpu-check's (greedy f32 decoding of the same model should give the same tokens).
"""
import argparse
import time

import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

PROMPT = "The lighthouse keeper climbed the stairs every evening, and"


def sync(device):
    if device == "cuda":
        torch.cuda.synchronize()


def best_time(fn, device, reps=3):
    best, out = float("inf"), None
    for _ in range(reps):
        sync(device)
        t = time.perf_counter()
        out = fn()
        sync(device)
        best = min(best, time.perf_counter() - t)
    return best, out


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--model", default="HuggingFaceTB/SmolLM2-135M")
    p.add_argument("--tokens", type=int, default=64)
    p.add_argument("--device", default="cuda", help="cuda; cpu only to try the script where there is no GPU")
    a = p.parse_args()
    n = a.tokens
    import transformers
    transformers.utils.logging.disable_progress_bar()
    where = torch.cuda.get_device_name() if a.device == "cuda" else a.device
    print("torch %s, transformers %s, %s" % (torch.__version__, transformers.__version__, where))
    tok = AutoTokenizer.from_pretrained(a.model)
    enc = tok(PROMPT, return_tensors="pt").to(a.device)
    ids = enc.input_ids
    for dtype, dname in ((torch.float32, "f32"), (torch.bfloat16, "bf16")):
        for mode in ("eager", "static cache + torch.compile (CUDA graphs)"):
            name = "%s, %s" % (dname, mode)
            try:
                # loaded, then converted: the same on every transformers version (torch_dtype became dtype)
                model = AutoModelForCausalLM.from_pretrained(a.model).to(device=a.device, dtype=dtype).eval()
                kw = dict(do_sample=False, pad_token_id=tok.eos_token_id, attention_mask=enc.attention_mask)
                if mode != "eager":
                    kw["cache_implementation"] = "static"
                    # fullgraph=False: transformers 4.57's forward has an import that TorchDynamo cannot capture
                    # (a graph break), so the model compiles as a few graphs, each still replayed as a CUDA graph
                    model.forward = torch.compile(model.forward, mode="reduce-overhead", fullgraph=False)
                gen = lambda k: model.generate(ids, max_new_tokens=k, min_new_tokens=k, **kw)
                with torch.no_grad():
                    gen(n), gen(1)  # warm-up, and compilation for the compiled path
                    t1, _ = best_time(lambda: gen(1), a.device)
                    tn, out = best_time(lambda: gen(n), a.device)
                step = (tn - t1) / (n - 1)
                print("%s: %.1f tokens/s decoding (%.2f ms a step)" % (name, 1 / step, step * 1e3))
                print("  generated: %r" % tok.decode(out[0, ids.shape[1]:]))
            except Exception as e:  # report and go on: one configuration failing should not hide the others
                print("%s: failed: %s" % (name, ("%s: %s" % (type(e).__name__, e)).splitlines()[0][:300]))
            finally:
                if a.device == "cuda":
                    torch.cuda.empty_cache()


if __name__ == "__main__":
    main()
