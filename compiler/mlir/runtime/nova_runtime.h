// What the runtime's files share (nova_runtime.c, nova_vdb.c): the tensor a compiled Nova program passes around, and
// the runtime's errors. A tensor is a NovaTensor*, which MLIR sees as an opaque !llvm.ptr.
#ifndef NOVA_RUNTIME_H
#define NOVA_RUNTIME_H

#include <stdint.h>

#define NOVA_MAX_RANK 6  // as the interpreter's TENSOR_MAX_RANK

typedef struct NovaTensor
{
    int32_t rank;
    int64_t shape[NOVA_MAX_RANK];    // outermost first
    int64_t strides[NOVA_MAX_RANK];  // row-major, in elements; the last is 1
    int64_t rows, cols;              // the 2-D view: cols is the last dimension, rows the product of the others
    int64_t size;                    // the number of elements
    int64_t references;              // nova_release frees the tensor when this reaches 0
    double* data;
    double* grad;                    // its gradient, size elements, or null before backward first adds to it
} NovaTensor;

// A runtime error at a Nova line: "prog.nova:4: runtime error[R0001]: ...", and the program stops
void nova_fail(int32_t line, const char* code, const char* message);

// A new tensor of zeros of rank dimensions (the unused ones 0)
NovaTensor* nova_zeros(int32_t line, int32_t rank, int64_t d0, int64_t d1, int64_t d2, int64_t d3, int64_t d4,
                       int64_t d5);

#endif
