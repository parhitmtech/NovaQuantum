// nova_device.h on GPUs, and the runtime's tensor operations as kernels (docs/DISTRIBUTED.md, G1): nova_runtime.c built
// with NOVA_TENSOR_GPU leaves both to this file. Each rank has a GPU (rank r, GPU r mod how many there are), and each of
// its two threads a stream, so the gradients' sums still overlap the backward pass.
//
// An operation is one kernel, a thread an element of the result, and each adds its terms in the order the host does.
// Built with EXACT=1 (no fused multiply-adds), everything but exp, tanh and a loss's sum gives the host's bits.
//
// Tensors are in managed memory, which the host can read and write too: a program fills and prints tensors element by
// element. Collectives' buffers are in each GPU's own memory, since the other GPUs read them over NVLink.
#ifdef __CUDACC__
#include <cuda_runtime.h>
#else
#include "cuda_on_host.h"
#endif
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#include <map>
#include <mutex>
#include <vector>

#include "../nova_device.h"

namespace {

void need(cudaError_t e, const char* what)
{
    if (e == cudaSuccess) return;
    fprintf(stderr, "nova: %s: %s\n", what, cudaGetErrorString(e));
    exit(1);
}

// A thread's GPU, its stream, and whether work it started may not have finished
struct Worker {
    int gpu = -1, rank = 0;
    bool helper = false;
    cudaStream_t stream = nullptr;
    bool busy = false;
};
thread_local Worker mine;

int gpus()
{
    static int count = [] {
        int n = 0;
        need(cudaGetDeviceCount(&n), "the GPUs");
        if (n == 0) need(cudaErrorNoDevice, "the GPUs");
        return n;
    }();
    return count;
}

void use(int gpu)
{
    need(cudaSetDevice(gpu), "a rank's GPU");
    need(cudaStreamCreate(&mine.stream), "a stream");
    mine.gpu = gpu;
}

Worker& worker()
{
    if (mine.gpu < 0) use(0);  // a program without ranks
    return mine;
}

// Freed memory is kept for the next tensor of its size, as a training step makes the same ones every time. A block freed
// may still be in use by work already started, so it goes only to the thread that freed it, whose work runs in order:
// what it starts next on the block runs after.
struct Pool {
    std::map<size_t, std::vector<void*>> blocks;
};
thread_local Pool pools[2];  // managed memory, the GPU's own
std::mutex shared;           // for the two below
std::map<void*, size_t> sizes;
std::map<int, Pool> returned;  // by rank: tensors its helper freed, after waiting for the work on them

void* take(size_t bytes, int kind)
{
    bytes = bytes ? (bytes + 255) / 256 * 256 : 256;
    Worker& w = worker();
    std::vector<void*>& kept = pools[kind].blocks[bytes];
    if (kept.empty() && !kind && !w.helper)
    {
        std::lock_guard<std::mutex> hold(shared);
        kept.swap(returned[w.rank].blocks[bytes]);
    }
    if (!kept.empty())
    {
        void* p = kept.back();
        kept.pop_back();
        return p;
    }
    void* p;
    need(kind ? cudaMalloc(&p, bytes) : cudaMallocManaged(&p, bytes), "memory for a tensor");
    if (!kind) cudaMemAdvise(p, bytes, cudaMemAdviseSetPreferredLocation, w.gpu);  // only where it goes: no error
    std::lock_guard<std::mutex> hold(shared);
    sizes[p] = bytes;
    return p;
}

void give(void* p, int kind)
{
    if (!p) return;
    if (mine.helper && !kind) nova_dev_host();
    std::lock_guard<std::mutex> hold(shared);
    size_t bytes = sizes[p];
    (mine.helper && !kind ? returned[mine.rank] : pools[kind]).blocks[bytes].push_back(p);
}

// f(i) for each i below n, on this thread's GPU
#ifdef __CUDACC__
template <class F>
__global__ void each_kernel(int64_t n, F f)
{
    int64_t stride = (int64_t)gridDim.x * blockDim.x;
    for (int64_t i = (int64_t)blockIdx.x * blockDim.x + threadIdx.x; i < n; i += stride) f(i);
}

template <class F>
void each(int64_t n, F f)
{
    if (n <= 0) return;
    Worker& w = worker();
    int64_t blocks = (n + 255) / 256;
    each_kernel<<<(int)(blocks < 65536 ? blocks : 65536), 256, 0, w.stream>>>(n, f);
    need(cudaGetLastError(), "a kernel");
    w.busy = true;
}
#else
template <class F>
void each(int64_t n, F f)
{
    for (int64_t i = 0; i < n; i++) f(i);
    worker().busy = true;
}
#endif

// The kernels the compiler wrote come as PTX, which CUDA's driver compiles for its GPU when the program first runs one. The
// driver's library is opened here, not linked, so that a program links on a machine without a GPU.
#ifdef __CUDACC__
struct Driver {
    int (*load)(void** module, const void* ptx, unsigned options, void* names, void** values);
    int (*find)(void** function, void* module, const char* name);
    int (*launch)(void* function, unsigned gx, unsigned gy, unsigned gz, unsigned bx, unsigned by, unsigned bz,
                  unsigned shared, cudaStream_t stream, void** arguments, void** extra);
    int (*text)(int error, const char** text);

    void check(int error, const char* what, const char* name)
    {
        if (!error) return;
        const char* why = "an error";
        text(error, &why);
        fprintf(stderr, "nova: %s %s: %s\n", what, name, why);
        exit(1);
    }
};

Driver& driver()
{
    static Driver d = [] {
        Driver d;
        void* library = dlopen("libcuda.so.1", RTLD_NOW);
        *(void**)&d.load = library ? dlsym(library, "cuModuleLoadDataEx") : nullptr;
        *(void**)&d.find = library ? dlsym(library, "cuModuleGetFunction") : nullptr;
        *(void**)&d.launch = library ? dlsym(library, "cuLaunchKernel") : nullptr;
        *(void**)&d.text = library ? dlsym(library, "cuGetErrorString") : nullptr;
        if (d.load && d.find && d.launch && d.text) return d;
        fprintf(stderr, "nova: CUDA's driver (libcuda.so.1) could not be opened\n");
        exit(1);
    }();
    return d;
}

// A kernel on this thread's GPU, found once. A thread has its own list, so none waits for another's.
void* find_kernel(const char* ptx, const char* name)
{
    static thread_local std::map<const char*, void*> found, modules;
    worker();  // the GPU, before anything is loaded on it
    void*& kernel = found[name];
    if (kernel) return kernel;
    void*& module = modules[ptx];
    if (!module) driver().check(driver().load(&module, ptx, 0, nullptr, nullptr), "compiling the program's kernels, for", name);
    driver().check(driver().find(&kernel, module, name), "finding the kernel", name);
    return kernel;
}
#endif

// Every rank's buffer, to pass to a kernel
const int MAX_RANKS = 16;
struct Buffers {
    double* at[MAX_RANKS];
};

}  // namespace

// ─── Memory ─────────────────────────────────────────────────────────────────

extern "C" {

void* nova_dev_alloc_raw(size_t bytes) { return take(bytes, 0); }

void* nova_dev_alloc(size_t bytes)
{
    void* p = take(bytes, 0);
    nova_dev_zero(p, bytes);
    return p;
}

void nova_dev_free(void* p) { give(p, 0); }
double* nova_dev_buffer(size_t n) { return (double*)take(n * sizeof(double), 1); }
void nova_dev_buffer_free(double* p) { give(p, 1); }

void nova_dev_copy(void* to, const void* from, size_t bytes)
{
    double* a = (double*)to;
    const double* b = (const double*)from;
    each((int64_t)(bytes / sizeof(double)), [=] __device__(int64_t i) { a[i] = b[i]; });
}

void nova_dev_copy_rows(double* to, int64_t to_cols, const double* from, int64_t from_cols, int64_t cols, int64_t rows)
{
    each(rows * cols, [=] __device__(int64_t i) { to[i / cols * to_cols + i % cols] = from[i / cols * from_cols + i % cols]; });
}

void nova_dev_fill(double* p, int64_t n, double value)
{
    each(n, [=] __device__(int64_t i) { p[i] = value; });
}

void nova_dev_zero(void* p, size_t bytes) { nova_dev_fill((double*)p, (int64_t)(bytes / sizeof(double)), 0.0); }

void nova_dev_host(void)
{
    if (!mine.busy) return;
    need(cudaStreamSynchronize(mine.stream), "the GPU's work");
    mine.busy = false;
}

void nova_dev_launch(int64_t n, NovaSlot* slots, int32_t count, NovaHostKernel host, const char* ptx, const char* name)
{
    if (n <= 0) return;
#ifdef __CUDACC__
    (void)host;
    if (!ptx)
    {
        fprintf(stderr, "nova: the program has no kernels for a GPU: compile it with --gpu\n");
        exit(1);
    }
    void* arguments[256];
    for (int32_t k = 0; k < count; k++) arguments[k] = &slots[k];
    void* kernel = find_kernel(ptx, name);
    int64_t blocks = (n + 255) / 256;
    driver().check(driver().launch(kernel, (unsigned)(blocks < 65536 ? blocks : 65536), 1, 1, 256, 1, 1, 0, worker().stream,
                                   arguments, nullptr),
                   "starting the kernel", name);
#else
    (void)count, (void)ptx, (void)name;
    host(0, n, slots);
#endif
    worker().busy = true;
}

// ─── Graphs' kernels ────────────────────────────────────────────────────────

// What a program compiled with --graph --gpu calls (docs/GRAPH_IR.md, R4): MLIR's gpu-to-llvm writes each launch, buffer
// and copy of a graph's kernels as these, and the translation to LLVM IR loads the kernels' PTX at each launch. They run
// on this thread's stream, after the runtime's own work and before what comes next, so nothing waits that need not: the
// stream "made" for a graph is the thread's, and waiting for it is left to the next read from the host (nova_dev_host).
// A module is loaded once and kept, as find_kernel's are, and a buffer comes from the GPU's pool and goes back to it.
#ifdef __CUDACC__
void* mgpuModuleLoadJIT(void* ptx, int optLevel)
{
    (void)optLevel;  // the driver's own, as for the kernels fusion writes
    static thread_local std::map<void*, void*> loaded;
    worker();
    void*& module = loaded[ptx];
    if (!module) driver().check(driver().load(&module, ptx, 0, nullptr, nullptr), "compiling a graph's kernels", "");
    return module;
}

void* mgpuModuleLoad(void* data, size_t bytes)
{
    (void)bytes;
    return mgpuModuleLoadJIT(data, 0);
}

void mgpuModuleUnload(void* module) { (void)module; }  // kept for the next launch

void* mgpuModuleGetFunction(void* module, const char* name)
{
    void* kernel = nullptr;
    driver().check(driver().find(&kernel, module, name), "finding the kernel", name);
    return kernel;
}

void mgpuLaunchKernel(void* kernel, intptr_t gx, intptr_t gy, intptr_t gz, intptr_t bx, intptr_t by, intptr_t bz,
                      int32_t shared, void* stream, void** arguments, void** extra, size_t count)
{
    (void)count;
    driver().check(driver().launch(kernel, (unsigned)gx, (unsigned)gy, (unsigned)gz, (unsigned)bx, (unsigned)by,
                                   (unsigned)bz, (unsigned)shared, (cudaStream_t)stream, arguments, extra),
                   "starting a graph's kernel", "");
    worker().busy = true;
}

void* mgpuStreamCreate(void) { return worker().stream; }
void mgpuStreamDestroy(void* stream) { (void)stream; }
void mgpuStreamSynchronize(void* stream) { (void)stream; }  // the next read from the host waits

void* mgpuMemAlloc(uint64_t bytes, void* stream, bool hostShared)
{
    (void)stream, (void)hostShared;
    return take((size_t)bytes, 1);
}

void mgpuMemFree(void* p, void* stream)
{
    (void)stream;
    give(p, 1);  // to this thread's pool: its next use comes after the work on it, on the same stream
}

void mgpuMemcpy(void* to, void* from, size_t bytes, void* stream)
{
    (void)stream;
    need(cudaMemcpyAsync(to, from, bytes, cudaMemcpyDefault, worker().stream), "a copy between a graph's buffers");
    worker().busy = true;
}
#endif

// ─── Ranks ──────────────────────────────────────────────────────────────────

void nova_dev_rank(int r, int helper)
{
    int n = gpus(), gpu = r % n;
    use(gpu);
    mine.rank = r;
    mine.helper = helper;
    for (int q = 0; q < n; q++)  // a rank's GPU reads every other's buffers
    {
        if (q == gpu) continue;
        int can = 0;
        cudaDeviceCanAccessPeer(&can, gpu, q);
        cudaError_t e = can ? cudaDeviceEnablePeerAccess(q, 0) : cudaErrorPeerAccessUnsupported;
        if (e != cudaErrorPeerAccessAlreadyEnabled) need(e, "a GPU reading another's memory");
    }
    cudaGetLastError();  // clear "already enabled"
}

void* nova_dev_mark(void)
{
    if (!mine.busy) return NULL;
    cudaEvent_t e;
    need(cudaEventCreateWithFlags(&e, cudaEventDisableTiming), "an event");
    need(cudaEventRecord(e, mine.stream), "an event");
    return e;
}

void nova_dev_after(void* mark)
{
    if (!mark) return;
    need(cudaStreamWaitEvent(worker().stream, (cudaEvent_t)mark, 0), "waiting for an event");
    mine.busy = true;
    cudaEventDestroy((cudaEvent_t)mark);  // freed once it has happened
}

void nova_dev_sum_chunk(double* const* buffers, int N, int r, const size_t* at)
{
    Buffers b;
    if (N > MAX_RANKS) need(cudaErrorInvalidValue, "more than 16 ranks");
    for (int q = 0; q < N; q++) b.at[q] = buffers[q] + at[r];
    each((int64_t)(at[r + 1] - at[r]), [=] __device__(int64_t i) {
        double sum = b.at[0][i];
        for (int q = 1; q < N; q++) sum += b.at[q][i];
        b.at[r][i] = sum;
    });
}

void nova_dev_take_chunks(double* const* buffers, int N, int r, const size_t* at)
{
    for (int q = 0; q < N; q++)
    {
        if (q == r) continue;
        double* to = buffers[r] + at[q];
        const double* from = buffers[q] + at[q];
        each((int64_t)(at[q + 1] - at[q]), [=] __device__(int64_t i) { to[i] = from[i]; });
    }
}

// ─── Element by element ─────────────────────────────────────────────────────

NovaTensor* nova_add(int32_t line, NovaTensor* a, NovaTensor* b)
{
    if (a->rows == 1 && b->rows > 1)  // + commutes: a row on the left moves to the right, the side that broadcasts
    {
        NovaTensor* swap = a;
        a = b;
        b = swap;
    }
    nova_require_elementwise(line, "+", a, b, 1);
    NovaTensor* t = nova_allocate_like(line, a);
    const double *A = a->data, *B = b->data;
    double* C = t->data;
    int64_t cols = a->rows == b->rows && a->cols == b->cols ? a->size : a->cols;  // else b is a row, added to each
    each(a->size, [=] __device__(int64_t i) { C[i] = A[i] + B[i % cols]; });
    return t;
}

NovaTensor* nova_sub(int32_t line, NovaTensor* a, NovaTensor* b)
{
    nova_require_elementwise(line, "-", a, b, 1);
    NovaTensor* t = nova_allocate_like(line, a);
    const double *A = a->data, *B = b->data;
    double* C = t->data;
    int64_t cols = a->rows == b->rows && a->cols == b->cols ? a->size : a->cols;
    each(a->size, [=] __device__(int64_t i) { C[i] = A[i] - B[i % cols]; });
    return t;
}

NovaTensor* nova_mul(int32_t line, NovaTensor* a, NovaTensor* b)
{
    nova_require_elementwise(line, "*", a, b, 0);
    NovaTensor* t = nova_allocate_like(line, a);
    const double *A = a->data, *B = b->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t i) { C[i] = A[i] * B[i]; });
    return t;
}

NovaTensor* nova_div(int32_t line, NovaTensor* a, NovaTensor* b)
{
    nova_require_elementwise(line, "/", a, b, 0);
    NovaTensor* t = nova_allocate_like(line, a);
    const double *A = a->data, *B = b->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t i) { C[i] = A[i] / B[i]; });
    return t;
}

NovaTensor* nova_scale(int32_t line, NovaTensor* a, double k)
{
    NovaTensor* t = nova_allocate_like(line, a);
    const double* A = a->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t i) { C[i] = A[i] * k; });
    return t;
}

NovaTensor* nova_add_scalar(int32_t line, NovaTensor* a, double k)
{
    NovaTensor* t = nova_allocate_like(line, a);
    const double* A = a->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t i) { C[i] = A[i] + k; });
    return t;
}

// ─── Gradients and the optimizers ───────────────────────────────────────────

void nova_accumulate_grad(int32_t line, NovaTensor* t, const NovaTensor* g)
{
    nova_require_elementwise(line, "backward", t, g, 0);
    nova_make_grad(line, t);
    double* to = t->grad;
    const double* G = g->data;
    each(t->size, [=] __device__(int64_t i) { to[i] += G[i]; });
}

void nova_grad_step(NovaTensor* t, double lr)
{
    int64_t lo, hi;
    double* g = nova_step_range(t, &lo, &hi);
    if (!g) return;
    double* d = t->data + (t->compact ? 0 : lo);  // a compact tensor holds only its share
    each(hi - lo, [=] __device__(int64_t i) {
        d[i] -= lr * g[i];
        g[i] = 0.0;
    });
    if (t->sharded && t->grad) nova_dev_zero(t->grad, (size_t)t->size * sizeof(double));
}

void nova_adam_step(NovaTensor* t, double lr)
{
    int64_t lo, hi;
    double* g = nova_step_range(t, &lo, &hi);
    if (!g) return;
    nova_make_moments(t, hi - lo);
    const double b1 = 0.9, b2 = 0.999, eps = 1e-8;
    t->steps++;
    double c1 = 1.0 - pow(b1, (double)t->steps), c2 = 1.0 - pow(b2, (double)t->steps);
    double *d = t->data + (t->compact ? 0 : lo), *m = t->moment1, *v = t->moment2;
    each(hi - lo, [=] __device__(int64_t i) {
        m[i] = b1 * m[i] + (1.0 - b1) * g[i];
        v[i] = b2 * v[i] + (1.0 - b2) * g[i] * g[i];
        d[i] -= lr * (m[i] / c1) / (sqrt(v[i] / c2) + eps);
        g[i] = 0.0;
    });
    if (t->sharded && t->grad) nova_dev_zero(t->grad, (size_t)t->size * sizeof(double));
}

NovaTensor* nova_sum_to(int32_t line, const NovaTensor* g, const NovaTensor* like)
{
    if (nova_same_shape(g, like))
    {
        NovaTensor* t = nova_allocate_like(line, like);
        nova_dev_copy(t->data, g->data, (size_t)g->size * sizeof(double));
        return t;
    }
    nova_require_elementwise(line, "backward", g, like, 1);
    NovaTensor* t = nova_allocate_like(line, like);
    const double* G = g->data;
    double* C = t->data;
    int64_t rows = g->rows, cols = g->cols;
    each(cols, [=] __device__(int64_t j) {
        double s = 0.0;
        for (int64_t i = 0; i < rows; i++) s += G[i * cols + j];
        C[j] = s;
    });
    return t;
}

// ─── Matmul ─────────────────────────────────────────────────────────────────

NovaTensor* nova_matmul(int32_t line, NovaTensor* a, NovaTensor* b)
{
    MatmulPlan p;
    nova_plan_matmul(line, a, b, &p);
    NovaTensor* c = nova_allocate(line, p.rank, p.shape);
    int64_t n = p.n, k = p.k, m = p.m;
    for (int64_t q = 0; q < p.batches; q++)
    {
        int64_t ai, bi;
        nova_plan_matrices(&p, q, &ai, &bi);
        const double *A = a->data + ai * n * k, *B = b->data + bi * k * m;
        double* C = c->data + q * n * m;
        each(n * m, [=] __device__(int64_t e) {
            int64_t i = e / m, j = e % m;
            double s = 0.0;
            for (int64_t t = 0; t < k; t++) s += A[i * k + t] * B[t * m + j];
            C[e] = s;
        });
    }
    return c;
}

// a's gradient, g @ b^T, and b's, a^T @ g: added product by product, since a matrix may be in several products
NovaTensor* nova_matmul_grad_lhs(int32_t line, const NovaTensor* g, const NovaTensor* a, const NovaTensor* b)
{
    MatmulPlan p;
    nova_plan_matmul(line, a, b, &p);
    NovaTensor* d = nova_allocate_like(line, a);
    int64_t n = p.n, k = p.k, m = p.m;
    for (int64_t q = 0; q < p.batches; q++)
    {
        int64_t ai, bi;
        nova_plan_matrices(&p, q, &ai, &bi);
        const double *G = g->data + q * n * m, *B = b->data + bi * k * m;
        double* D = d->data + ai * n * k;
        each(n * k, [=] __device__(int64_t e) {
            int64_t i = e / k, t = e % k;
            double s = D[e];
            for (int64_t j = 0; j < m; j++) s += G[i * m + j] * B[t * m + j];
            D[e] = s;
        });
    }
    return d;
}

NovaTensor* nova_matmul_grad_rhs(int32_t line, const NovaTensor* g, const NovaTensor* a, const NovaTensor* b)
{
    MatmulPlan p;
    nova_plan_matmul(line, a, b, &p);
    NovaTensor* d = nova_allocate_like(line, b);
    int64_t n = p.n, k = p.k, m = p.m;
    for (int64_t q = 0; q < p.batches; q++)
    {
        int64_t ai, bi;
        nova_plan_matrices(&p, q, &ai, &bi);
        const double *G = g->data + q * n * m, *A = a->data + ai * n * k;
        double* D = d->data + bi * k * m;
        each(k * m, [=] __device__(int64_t e) {
            int64_t t = e / m, j = e % m;
            double s = D[e];
            for (int64_t i = 0; i < n; i++) s += A[i * k + t] * G[i * m + j];
            D[e] = s;
        });
    }
    return d;
}

NovaTensor* nova_transpose(int32_t line, const NovaTensor* a)
{
    if (a->rank > 2)
    {
        char message[160];
        snprintf(message, sizeof message,
                 "tensor_T supports 1-D and 2-D tensors only (got rank %d); use tensor_reshape first", a->rank);
        nova_fail(line, "R0003", message);
    }
    int64_t shape[2] = {a->cols, a->rows}, rows = a->rows, cols = a->cols;
    NovaTensor* t = nova_allocate(line, 2, shape);
    const double* A = a->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t e) { C[e] = A[e % rows * cols + e / rows]; });
    return t;
}

// ─── Activations, sums and losses ───────────────────────────────────────────

NovaTensor* nova_relu(int32_t line, const NovaTensor* a)
{
    NovaTensor* t = nova_allocate_like(line, a);
    const double* A = a->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t i) { C[i] = A[i] > 0.0 ? A[i] : 0.0; });
    return t;
}

NovaTensor* nova_sigmoid(int32_t line, const NovaTensor* a)
{
    NovaTensor* t = nova_allocate_like(line, a);
    const double* A = a->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t i) { C[i] = 1.0 / (1.0 + exp(-A[i])); });
    return t;
}

NovaTensor* nova_tanh(int32_t line, const NovaTensor* a)
{
    NovaTensor* t = nova_allocate_like(line, a);
    const double* A = a->data;
    double* C = t->data;
    each(a->size, [=] __device__(int64_t i) { C[i] = tanh(A[i]); });
    return t;
}

NovaTensor* nova_relu_grad(int32_t line, const NovaTensor* g, const NovaTensor* x)
{
    NovaTensor* t = nova_allocate_like(line, x);
    const double *G = g->data, *X = x->data;
    double* D = t->data;
    each(x->size, [=] __device__(int64_t i) { D[i] = X[i] > 0.0 ? G[i] : 0.0; });
    return t;
}

NovaTensor* nova_sigmoid_grad(int32_t line, const NovaTensor* g, const NovaTensor* y)
{
    NovaTensor* t = nova_allocate_like(line, y);
    const double *G = g->data, *Y = y->data;
    double* D = t->data;
    each(y->size, [=] __device__(int64_t i) { D[i] = G[i] * Y[i] * (1.0 - Y[i]); });
    return t;
}

NovaTensor* nova_tanh_grad(int32_t line, const NovaTensor* g, const NovaTensor* y)
{
    NovaTensor* t = nova_allocate_like(line, y);
    const double *G = g->data, *Y = y->data;
    double* D = t->data;
    each(y->size, [=] __device__(int64_t i) { D[i] = G[i] * (1.0 - Y[i] * Y[i]); });
    return t;
}

NovaTensor* nova_sum_rows(int32_t line, const NovaTensor* a)
{
    int64_t shape[2] = {1, a->cols}, rows = a->rows, cols = a->cols;
    NovaTensor* t = nova_allocate(line, 2, shape);
    const double* A = a->data;
    double* C = t->data;
    each(cols, [=] __device__(int64_t j) {
        double s = 0.0;
        for (int64_t i = 0; i < rows; i++) s += A[i * cols + j];
        C[j] = s;
    });
    return t;
}

NovaTensor* nova_broadcast_rows(int32_t line, const NovaTensor* g, const NovaTensor* like)
{
    NovaTensor* t = nova_allocate_like(line, like);
    const double* G = g->data;
    double* D = t->data;
    int64_t cols = like->cols;
    each(like->size, [=] __device__(int64_t i) { D[i] = G[i % cols]; });
    return t;
}

// The squares summed in blocks of 1024, then the blocks' sums: a thread each, then one. The host adds them all in order,
// so the two can differ in the last bits.
NovaTensor* nova_mse_loss(int32_t line, const NovaTensor* p, const NovaTensor* t)
{
    if (p->size != t->size)
    {
        char message[160];
        snprintf(message, sizeof message, "mse_loss needs tensors of the same size (got %lld and %lld elements)",
                 (long long)p->size, (long long)t->size);
        nova_fail(line, "R0003", message);
    }
    int64_t n = p->size, blocks = (n + 1023) / 1024, shape[2] = {1, 1};
    const double *P = p->data, *T = t->data;
    double* sums = nova_dev_buffer((size_t)blocks);
    each(blocks, [=] __device__(int64_t b) {
        double s = 0.0;
        for (int64_t i = b * 1024; i < n && i < (b + 1) * 1024; i++) s += (P[i] - T[i]) * (P[i] - T[i]);
        sums[b] = s;
    });
    NovaTensor* c = nova_allocate(line, 2, shape);
    double* C = c->data;
    each(1, [=] __device__(int64_t) {
        double s = 0.0;
        for (int64_t b = 0; b < blocks; b++) s += sums[b];
        C[0] = s / (double)n;
    });
    nova_dev_buffer_free(sums);
    return c;
}

NovaTensor* nova_mse_loss_grad(int32_t line, const NovaTensor* g, const NovaTensor* p, const NovaTensor* t)
{
    NovaTensor* d = nova_allocate_like(line, p);
    const double *G = g->data, *P = p->data, *T = t->data;
    double *D = d->data, two = 2.0 / (double)p->size;
    each(p->size, [=] __device__(int64_t i) { D[i] = two * G[0] * (P[i] - T[i]); });
    return d;
}

}  // extern "C"
