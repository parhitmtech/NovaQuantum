// The few CUDA calls nova_tensor_gpu.cu makes, on the host, so that CI can run its operations without a GPU: kernels are
// loops, everything is done when it returns, and NOVA_FAKE_GPUS says how many GPUs there are. It checks the arithmetic
// and the ranks' bookkeeping, not the ordering of streams.
#ifndef NOVA_CUDA_ON_HOST_H
#define NOVA_CUDA_ON_HOST_H

#include <stdlib.h>

#define __device__
typedef int cudaError_t;
typedef void *cudaStream_t, *cudaEvent_t;
enum { cudaSuccess, cudaErrorInvalidValue, cudaErrorNoDevice, cudaErrorPeerAccessAlreadyEnabled, cudaErrorPeerAccessUnsupported };
enum { cudaEventDisableTiming, cudaMemAdviseSetPreferredLocation };

static inline const char* cudaGetErrorString(cudaError_t) { return "an error"; }
static inline cudaError_t cudaGetLastError(void) { return cudaSuccess; }
static inline cudaError_t cudaGetDeviceCount(int* n)
{
    const char* fake = getenv("NOVA_FAKE_GPUS");
    *n = fake ? atoi(fake) : 4;
    return cudaSuccess;
}
static inline cudaError_t cudaSetDevice(int) { return cudaSuccess; }
static inline cudaError_t cudaStreamCreate(cudaStream_t* s) { return *s = nullptr, cudaSuccess; }
static inline cudaError_t cudaStreamSynchronize(cudaStream_t) { return cudaSuccess; }
static inline cudaError_t cudaStreamWaitEvent(cudaStream_t, cudaEvent_t, unsigned) { return cudaSuccess; }
static inline cudaError_t cudaMalloc(void** p, size_t n) { return (*p = malloc(n)) ? cudaSuccess : cudaErrorInvalidValue; }
static inline cudaError_t cudaMallocManaged(void** p, size_t n) { return cudaMalloc(p, n); }
static inline cudaError_t cudaMemAdvise(const void*, size_t, int, int) { return cudaSuccess; }
static inline cudaError_t cudaDeviceCanAccessPeer(int* can, int, int) { return *can = 1, cudaSuccess; }
static inline cudaError_t cudaDeviceEnablePeerAccess(int, unsigned) { return cudaSuccess; }
static inline cudaError_t cudaEventCreateWithFlags(cudaEvent_t* e, unsigned) { return *e = malloc(1), cudaSuccess; }
static inline cudaError_t cudaEventRecord(cudaEvent_t, cudaStream_t) { return cudaSuccess; }
static inline cudaError_t cudaEventDestroy(cudaEvent_t e) { return free(e), cudaSuccess; }

#endif
