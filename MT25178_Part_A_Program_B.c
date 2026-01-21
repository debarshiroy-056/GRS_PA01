#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <string.h>
#include "MT25178_Part_B_Workers.h"

// Program B: Creates threads using pthread
// Usage: ./programB <cpu|mem|io> [num_threads]

// Wrapper to pass arguments to the thread start routine
void *thread_wrapper(void *arg) {
    char *mode = (char *)arg;

    if (strcmp(mode, "cpu") == 0) {
        run_cpu_worker(LOOP_COUNT);
    } else if (strcmp(mode, "mem") == 0) {
        run_mem_worker(LOOP_COUNT);
    } else if (strcmp(mode, "io") == 0) {
        run_io_worker(LOOP_COUNT);
    } else {
        fprintf(stderr, "Invalid mode: %s\n", mode);
    }
    return NULL;
}

int main(int argc, char *argv[]) {
    if (argc < 2) {
        fprintf(stderr, "Usage: %s <cpu|mem|io> [num_threads]\n", argv[0]);
        return 1;
    }

    char *mode = argv[1];
    int num_threads = 2; // Default as per assignment Part A

    // Optional: Allow changing number of threads (useful for Part D)
    if (argc > 2) {
        num_threads = atoi(argv[2]);
    }

    printf("Starting Program B with %d threads executing '%s' task...\n", num_threads, mode);

    pthread_t *threads = malloc(sizeof(pthread_t) * num_threads);
    if (!threads) {
        perror("Failed to allocate memory for threads");
        return 1;
    }

    // Create threads
    for (int i = 0; i < num_threads; i++) {
        if (pthread_create(&threads[i], NULL, thread_wrapper, (void *)mode) != 0) {
            perror("Failed to create thread");
            free(threads);
            return 1;
        }
    }

    // Join threads (wait for them to finish)
    for (int i = 0; i < num_threads; i++) {
        pthread_join(threads[i], NULL);
    }

    free(threads);
    printf("All threads finished.\n");
    return 0;
}
