#ifndef WORKER_H
#define WORKER_H

// CPU intensive task
void cpu_worker(void);

// Memory intensive task
void mem_worker(void);

// I/O intensive task
void io_worker(void);

#endif