// Where a compiled program's tensors live and who computes on them (docs/DISTRIBUTED.md, G1). nova_runtime.c and
// nova_ranks.c go through these for every byte of a tensor; nova_device.c does them on the host, as before, and
// gpu/nova_tensor_gpu.cu on GPUs, one for each rank, where a call starts work and returns before it is done.
#ifndef NOVA_DEVICE_H
#define NOVA_DEVICE_H

#include <stddef.h>
#include <stdint.h>

#include "nova_runtime.h"

#ifdef __cplusplus
extern "C" {
#endif

// ─── Memory ─────────────────────────────────────────────────────────────────

void* nova_dev_alloc(size_t bytes);  // zeros; the host can read and write it too, after nova_dev_host
void* nova_dev_alloc_raw(size_t bytes);  // the same, not zeroed: for a result every element of which a kernel writes
void nova_dev_free(void* p);         // null is fine; work already started on it still finishes
void nova_dev_copy(void* to, const void* from, size_t bytes);
void nova_dev_copy_rows(double* to, int64_t to_cols, const double* from, int64_t from_cols, int64_t cols, int64_t rows);
void nova_dev_zero(void* p, size_t bytes);
void nova_dev_fill(double* p, int64_t n, double value);

// Before the host reads or writes a tensor: what this thread started is done
void nova_dev_host(void);

// ─── Kernels the compiler wrote (docs/FUSION.md) ────────────────────────────

typedef union NovaSlot  // a kernel's argument
{
    int64_t i;
    double x;
    double* p;
} NovaSlot;
typedef void (*NovaHostKernel)(int64_t from, int64_t to, NovaSlot* slots);

// Runs a kernel over n elements: host here, and on a GPU the function name of ptx, whose arguments are the slots
void nova_dev_launch(int64_t n, NovaSlot* slots, int32_t count, NovaHostKernel host, const char* ptx, const char* name);

// ─── Ranks ──────────────────────────────────────────────────────────────────

// This thread works for rank r: on its GPU, in an order of its own. A rank's communication thread is its helper: what it
// frees goes back to the rank's program thread, which made it.
void nova_dev_rank(int r, int helper);

// A point in this thread's work, which another thread's later work waits for (nova_dev_after frees it)
void* nova_dev_mark(void);
void nova_dev_after(void* mark);

// A buffer of n doubles for a collective, which every rank's GPU can read; not zeroed
double* nova_dev_buffer(size_t n);
void nova_dev_buffer_free(double* p);

// The two halves of the direct exchange (gpu/dist, P5), on every rank's buffer, cut into N chunks: chunk q is at[q] to
// at[q + 1] - 1. First rank r's own chunk becomes every rank's sum of it; then rank r copies the others' chunks.
void nova_dev_sum_chunk(double* const* buffers, int N, int r, const size_t* at);
void nova_dev_take_chunks(double* const* buffers, int N, int r, const size_t* at);

// ─── What nova_runtime.c shares with the GPU's operations ───────────────────

NovaTensor* nova_allocate(int32_t line, int32_t rank, const int64_t* shape);
NovaTensor* nova_allocate_like(int32_t line, const NovaTensor* t);
int nova_same_shape(const NovaTensor* a, const NovaTensor* b);
void nova_require_elementwise(int32_t line, const char* op, const NovaTensor* a, const NovaTensor* b, int rowBroadcast);
void nova_make_grad(int32_t line, NovaTensor* t);  // t's gradient, zeros, against the budget, if it has none
double* nova_step_range(NovaTensor* t, int64_t* lo, int64_t* hi);
void nova_make_moments(NovaTensor* t, int64_t n);

// The interpreter's matmul_plan: a right side of rank 1 or 2 is one (k x m) matrix every row of the left side
// meets, (..., n, k) @ (k, m); a right side of rank 3 or more is a batched matmul, (b..., n, k) @ (b..., k, m), the
// batch dimensions broadcast as NumPy's do. The product and its two gradients share it, so they agree on which of a's
// and b's matrices each product q takes.
typedef struct MatmulPlan
{
    int64_t n, k, m, batches;
    int32_t batch;                                                           // batch dimensions, 0 for one product
    int64_t aDims[NOVA_MAX_RANK], bDims[NOVA_MAX_RANK], out[NOVA_MAX_RANK];  // lined up from the right
    int32_t rank;                                                            // the product's shape
    int64_t shape[NOVA_MAX_RANK];
} MatmulPlan;

void nova_plan_matmul(int32_t line, const NovaTensor* a, const NovaTensor* b, MatmulPlan* p);
void nova_plan_matrices(const MatmulPlan* p, int64_t q, int64_t* ai, int64_t* bi);

#ifdef __cplusplus
}
#endif

#endif
