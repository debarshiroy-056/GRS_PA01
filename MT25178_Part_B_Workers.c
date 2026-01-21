#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <unistd.h>
#include "MT25178_Part_B_Workers.h"

/* * 1. CPU Intensive Task
 * Tuned for LOOP_COUNT = 8000
 */
void run_cpu_worker(size_t iterations) {
    double result = 0.0;
    for (size_t i = 0; i < iterations; i++) {
        // Reduced inner loop from 50000 to 20000 to aim for ~10 seconds
        for (int j = 0; j < 20000; j++) { 
            result += sqrt((double)i * j) + pow((double)j, 1.5);
        }
    }
    if (result < 0) printf("Ignore this: %f\n", result);
}

/* * 2. Memory Intensive Task
 * Tuned: Allocates HUGE memory (visible), but processes smaller chunks (fast)
 */
void run_mem_worker(size_t iterations) {
    // 1. Allocate HUGE memory (500 MB) so it shows up in 'top' stats
    size_t total_size = 500 * 1024 * 1024; 
    char *buffer = (char *)malloc(total_size);
    
    if (!buffer) {
        perror("Memory allocation failed");
        return;
    }

    // Initialize memory to ensure OS actually assigns physical RAM (Page Faulting)
    // We touch every page (4KB) once.
    for (size_t k = 0; k < total_size; k += 4096) {
        buffer[k] = 1;
    }

    // 2. The loop: Process only a smaller chunk (e.g., 5 MB) per iteration
    // This keeps the duration short (~10-15s) despite the huge allocation.
    size_t chunk_size = 5 * 1024 * 1024; 
    
    for (size_t i = 0; i < iterations; i++) {
        // We write to the buffer to stress memory bandwidth
        // Using a shifting offset ensures we don't just hit L1/L2 cache
        size_t offset = (i * 1024) % (total_size - chunk_size);
        memset(buffer + offset, (i % 256), chunk_size);
    }

    free(buffer);
}

/* 3. I/O Intensive Task (Unchanged) */
void run_io_worker(size_t iterations) {
    const char *filename = "io_test_file.tmp";
    FILE *fp = fopen(filename, "w+");
    if (!fp) { perror("File failed"); return; }
    const char *data = "This is a line of text to test I/O operations.\n";
    for (size_t i = 0; i < iterations; i++) {
        fprintf(fp, "%s", data);
        fflush(fp); 
    }
    fclose(fp);
    remove(filename);
}
