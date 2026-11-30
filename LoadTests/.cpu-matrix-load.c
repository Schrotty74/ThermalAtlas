#define ACCELERATE_NEW_LAPACK
#include <Accelerate/Accelerate.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    enum { side = 512, elements = side * side };
    float *left = calloc(elements, sizeof(*left));
    float *right = calloc(elements, sizeof(*right));
    float *out = calloc(elements, sizeof(*out));
    if (!left || !right || !out) {
        fputs("CPU-Matrizen konnten nicht reserviert werden.\n", stderr);
        return 1;
    }
    if (__builtin_available(macOS 15.0, *)) {
        BLASSetThreading(BLAS_THREADING_SINGLE_THREADED);
    }
    for (size_t i = 0; i < elements; ++i) {
        left[i] = (float)(i % 31) / 512.0f;
        right[i] = (float)(i % 29) / 512.0f;
    }
    // The parent script owns the timer and terminates these workers.
    while (true) {
        cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans,
                    side, side, side, 1.0f, left, side, right, side, 0.0f, out, side);
        left[0] = out[0] / (float)side;
    }
}
