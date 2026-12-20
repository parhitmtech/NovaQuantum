// nova_device.h on the host: tensors in the process's memory, every call done when it returns, so there is nothing to
// wait for. A collective on the host is the ring in nova_ranks.c, which needs none of the exchange.
#include "nova_device.h"

#include <stdlib.h>
#include <string.h>

void* nova_dev_alloc(size_t bytes) { return calloc(bytes ? bytes : 1, 1); }
void* nova_dev_alloc_raw(size_t bytes) { return malloc(bytes ? bytes : 1); }
void nova_dev_free(void* p) { free(p); }
void nova_dev_copy(void* to, const void* from, size_t bytes) { memcpy(to, from, bytes); }
void nova_dev_zero(void* p, size_t bytes) { memset(p, 0, bytes); }
void nova_dev_host(void) {}
void nova_dev_rank(int r, int helper) { (void)r, (void)helper; }
void* nova_dev_mark(void) { return NULL; }
void nova_dev_after(void* mark) { (void)mark; }
double* nova_dev_buffer(size_t n) { return (double*)malloc((n ? n : 1) * sizeof(double)); }
void nova_dev_buffer_free(double* p) { free(p); }

void nova_dev_fill(double* p, int64_t n, double value)
{
    for (int64_t i = 0; i < n; i++) p[i] = value;
}

// rows rows of cols numbers, from a matrix with rows of from_cols into one with rows of to_cols
void nova_dev_copy_rows(double* to, int64_t to_cols, const double* from, int64_t from_cols, int64_t cols, int64_t rows)
{
    for (int64_t i = 0; i < rows; i++) memcpy(to + i * to_cols, from + i * from_cols, (size_t)cols * sizeof(double));
}

void nova_dev_launch(int64_t n, NovaSlot* slots, int32_t count, NovaHostKernel host, const char* ptx, const char* name)
{
    (void)count, (void)ptx, (void)name;
    host(0, n, slots);
}
