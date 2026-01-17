#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include "MT25011_Part_B_worker.h"
#include <math.h>
#include <fcntl.h>


#define ITERATIONS 1000   // last digit of rollno (1) × 10^3

/* --------------------------------------------------
 * CPU-INTENSIVE WORKER
 * Performs heavy arithmetic operations
 * Minimal memory and no I/O
 * -------------------------------------------------- */

void cpu_worker(void) {
    volatile double result = 0.0;

    for (int i = 0; i < 1000; i++) {                 // REQUIRED by assignment
        for (int j = 1; j <= 50000; j++) {           // heavy inner loop
            result += sin(j) * cos(j) / sqrt(j + 1);
        }
    }

    printf("CPU worker finished (result=%f)\n", result);
}

/* --------------------------------------------------
 * MEMORY-INTENSIVE WORKER
 * Large array allocation + frequent access
 * Causes cache misses and memory traffic
 * -------------------------------------------------- */
void mem_worker(void) {
    int size = 100000;
    int *array = (int *)malloc(size * sizeof(int));  //we will be required to access the heap memory

    if (!array) {
        perror("Memory allocation failed");
        return;
    }

    for (int i = 0; i < ITERATIONS; i++) {
        for (int j = 0; j < size; j++) {      // again and again mem access is required
            array[j] = (array[j] + i) % 100;
        }
    }

    printf("Memory worker finished\n");
    free(array);
}

/* --------------------------------------------------
 * I/O-INTENSIVE WORKER
 * Frequent disk write operations
 * CPU mostly waits for I/O completion
 * -------------------------------------------------- */
void io_worker(void) {
    int fd = open("output.txt", O_WRONLY | O_CREAT | O_APPEND, 0644);
    if (fd < 0) {
        perror("File open failed");
        return;
    }

    char buffer[64];

    for (int i = 0; i < ITERATIONS; i++) {
        int len = snprintf(buffer, sizeof(buffer), "I/O operation %d\n", i);
        write(fd, buffer, len);
        fsync(fd);   // FORCE physical disk write
    }

    close(fd);
    printf("I/O worker finished\n");
}
