#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>
#include <string.h>
#include "MT25178_Part_B_Workers.h"

// Program A: Creates processes using fork()
// Usage: ./programA <cpu|mem|io> [num_processes]

int main(int argc, char *argv[]) {
    if (argc < 2) {
        fprintf(stderr, "Usage: %s <cpu|mem|io> [num_processes]\n", argv[0]);
        return 1;
    }

    char *mode = argv[1];
    int num_processes = 2; // Default as per assignment Part A

    // Optional: Allow changing number of processes (useful for Part D)
    if (argc > 2) {
        num_processes = atoi(argv[2]);
    }

    printf("Starting Program A with %d processes executing '%s' task...\n", num_processes, mode);

    for (int i = 0; i < num_processes; i++) {
        pid_t pid = fork();

        if (pid < 0) {
            perror("Fork failed");
            exit(1);
        } else if (pid == 0) {
            // Child Process
            if (strcmp(mode, "cpu") == 0) {
                run_cpu_worker(LOOP_COUNT);
            } else if (strcmp(mode, "mem") == 0) {
                run_mem_worker(LOOP_COUNT);
            } else if (strcmp(mode, "io") == 0) {
                run_io_worker(LOOP_COUNT);
            } else {
                fprintf(stderr, "Invalid mode: %s. Use cpu, mem, or io.\n", mode);
                exit(1);
            }
            exit(0); // Child must exit after work is done
        }
    }

    // Parent Process: Wait for all children to finish
    for (int i = 0; i < num_processes; i++) {
        wait(NULL);
    }

    printf("All processes finished.\n");
    return 0;
}
