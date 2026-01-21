#ifndef WORKERS_H
#define WORKERS_H

#include <stddef.h> // for size_t

// The iteration count based on my roll number (MT25178 -> 8 -> 8000)
#define LOOP_COUNT 8000

// Function prototypes
void run_cpu_worker(size_t iterations);
void run_mem_worker(size_t iterations);
void run_io_worker(size_t iterations);

#endif
