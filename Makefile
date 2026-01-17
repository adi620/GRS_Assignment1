# Compiler
CC = gcc

# Source files
PROCESS_SRC = MT25011_Part_A_Program_A.c MT25011_Part_B_worker.c
THREAD_SRC  = MT25011_Part_A_Program_B.c MT25011_Part_B_worker.c

# Executables
PROCESS = process
THREAD  = thread

# Default target: build both programs
all: $(PROCESS) $(THREAD)

# Build process-based program (Program A)
$(PROCESS): $(PROCESS_SRC)
	$(CC) $(PROCESS_SRC) -o $(PROCESS) -lm

# Build thread-based program (Program B)
$(THREAD): $(THREAD_SRC)
	$(CC) $(THREAD_SRC) -o $(THREAD) -pthread -lm

# Make the Part C shell script executable
script:
	chmod +x MT25011_Part_C_shell.sh

# Run Part C experiments (compile + execute + generate CSV)
run: all script
	./MT25011_Part_C_shell.sh

# Clean generated files
clean:
	rm -f $(PROCESS) $(THREAD) MT25011_Part_C_CSV.csv time.txt
