#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>
#include "MT25011_Part_B_worker.h"

int main(int argc, char *argv[]) {

    if (argc != 2) {
        printf("Usage: %s <cpu|mem|io>\n", argv[0]);
        return 1;
    }

    pid_t pid1 = fork();

    if (pid1 == 0) {
        // Child process 1
        if (strcmp(argv[1], "cpu") == 0)
            cpu_worker();
        else if (strcmp(argv[1], "mem") == 0)
            mem_worker();
        else if (strcmp(argv[1], "io") == 0)
            io_worker();
        exit(0);
    }

    pid_t pid2 = fork();

    if (pid2 == 0) {
        // Child process 2
        if (strcmp(argv[1], "cpu") == 0)
            cpu_worker();
        else if (strcmp(argv[1], "mem") == 0)
            mem_worker();
        else if (strcmp(argv[1], "io") == 0)
            io_worker();
        exit(0);
    }

    // Parent waits for both children
    wait(NULL);
    wait(NULL);

    return 0;
}
