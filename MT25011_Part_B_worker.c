#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <math.h>
#include <fcntl.h>
#include <string.h>
#include "MT25011_Part_B_worker.h"

#define ITERATIONS 1000
#define IO_BUF_SIZE (128 * 1024)   // 128 KB

/* ---------------- CPU WORKER ---------------- */
void cpu_worker(void) {
    volatile double result = 0.0;

    for (int i = 0; i < 5000; i++) {
        for (int j = 1; j <= 100000; j++) {
            result += sin(j) * cos(j) / sqrt(j + 1);
        }
    }

    printf("CPU worker finished (result=%f)\n", result);
}

/* ---------------- MEMORY WORKER ---------------- */
void mem_worker(void) {
    int size = 50 * 1024 * 1024;   // ~200 MB

    int *array = malloc(size * sizeof(int));
    if (!array) {
        perror("malloc failed");
        return;
    }

    for (int i = 0; i < size; i++) {
        array[i] = i % 100;
    }

    for (int i = 0; i < ITERATIONS; i++) {
        for (int j = 0; j < size; j += 64) {
            array[j] = (array[j] + i) % 100;
        }
    }

    sleep(2);
    printf("Memory worker finished\n");
    free(array);
}

/* ---------------- IO WORKER (FIXED) ---------------- */
void io_worker(void) {
    char *buffer = malloc(IO_BUF_SIZE);
    if (!buffer) {
        perror("malloc failed in io_worker");
        return;
    }

    memset(buffer, 'A', IO_BUF_SIZE);

    char filename[256];
    snprintf(filename, sizeof(filename),
             "/tmp/io_worker_%d.dat", getpid());

    int fd = open(filename, O_CREAT | O_RDWR | O_TRUNC, 0644);
    if (fd < 0) {
        perror("open failed");
        free(buffer);
        return;
    }

    long long total_written = 0;
    long long total_read = 0;

    for (int i = 0; i < ITERATIONS; i++) {
        ssize_t w = write(fd, buffer, IO_BUF_SIZE);
        if (w <= 0) break;
        total_written += w;

        fsync(fd);
        lseek(fd, 0, SEEK_SET);

        ssize_t r = read(fd, buffer, IO_BUF_SIZE);
        if (r <= 0) break;
        total_read += r;

        lseek(fd, 0, SEEK_SET);
    }

    close(fd);
    unlink(filename);
    free(buffer);

    printf("I/O worker finished\n");
    printf("IO_STATS read_bytes=%lld write_bytes=%lld\n",
           total_read, total_written);
}
