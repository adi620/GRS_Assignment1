#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include "MT25011_Part_B_worker.h"

void* thread_func(void* arg) {
    char* worker = (char*)arg;

    if (strcmp(worker, "cpu") == 0)
        cpu_worker();
    else if (strcmp(worker, "mem") == 0)
        mem_worker();
    else if (strcmp(worker, "io") == 0)
        io_worker();

    return NULL;
}

int main(int argc, char *argv[]) {

    if (argc != 2) {
        printf("Usage: %s <cpu|mem|io>\n", argv[0]);
        return 1;
    }

    pthread_t t1, t2;

    // Create 2 threads (main thread not counted)
    pthread_create(&t1, NULL, thread_func, argv[1]);
    pthread_create(&t2, NULL, thread_func, argv[1]);

    pthread_join(t1, NULL);
    pthread_join(t2, NULL);

    return 0;
}
