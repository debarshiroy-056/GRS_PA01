# Student's Name : Debarshi Roy
# Roll Number : MT25178
# Assignment: PA01

CC = gcc
CFLAGS = -Wall -Wextra -pthread
LIBS = -lm

# Source Files
SRC_A = MT25178_Part_A_Program_A.c
SRC_B = MT25178_Part_A_Program_B.c
WORKER_SRC = MT25178_Part_B_Workers.c
WORKER_HEADER = MT25178_Part_B_Workers.h

# Object Files
WORKER_OBJ = MT25178_Part_B_Workers.o

# Targets
all: programA programB

# Compile Worker Object
$(WORKER_OBJ): $(WORKER_SRC) $(WORKER_HEADER)
	$(CC) $(CFLAGS) -c $(WORKER_SRC) -o $(WORKER_OBJ)

# Compile Program A (Processes)
programA: $(SRC_A) $(WORKER_OBJ)
	$(CC) $(CFLAGS) $(SRC_A) $(WORKER_OBJ) -o programA $(LIBS)

# Compile Program B (Threads)
programB: $(SRC_B) $(WORKER_OBJ)
	$(CC) $(CFLAGS) $(SRC_B) $(WORKER_OBJ) -o programB $(LIBS)

clean:
	rm -f *.o programA programB io_test_file.tmp
