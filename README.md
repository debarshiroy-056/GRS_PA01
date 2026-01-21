# PA01: Processes and Threads
# Name of the student: Debarshi Roy
# Roll Number: MT25178
# Course: Graduate Systems (CSE638)

---

## Project Overview
This repository contains the implementation for Assignment 1, comparing the performance overhead and scalability of **Processes (fork)** versus **Threads (pthread)** under CPU, Memory, and I/O intensive workloads.

## File Structure

### Source Code
* `MT25178_Part_A_Program_A.c`: Main program that creates process-based workers using `fork()`.
* `MT25178_Part_A_Program_B.c`: Main program that creates thread-based workers using `pthread_create()`.
* `MT25178_Part_B_Workers.c`: Implementation of the 3 worker functions (CPU, Memory, I/O).
* `MT25178_Part_B_Workers.h`: Header file defining worker interfaces and loop constants.
* `Makefile`: Build script to compile the object files and executables.

### Automation Scripts
* `MT25178_Part_C_shell.sh`: Automates the base experiment (2 workers) and captures resource usage.
* `MT25178_Part_D_shell.sh`: Automates the scaling experiment (2 to 8 workers) for scalability analysis.
* `plot_results.py`: Python script to generate visualization plots from the CSV data.

### Data & Visuals
* `MT25178_Part_C_CSV.csv`: Raw measurement data from Part C.
* `MT25178_Part_D_CSV.csv`: Raw measurement data from Part D.
* `MT25178_Part_D_Plot_CPU_Time.png`: Plot showing execution time vs. worker count (CPU).
* `MT25178_Part_D_Plot_Mem_Time.png`: Plot showing execution time vs. worker count (Memory).
* `MT25178_Part_D_Plot_Mem_Usage.png`: Plot showing memory usage vs. worker count.
* `MT25178_Part_D_Plot_IO_Time.png`: Plot showing execution time vs. worker count (I/O).

---

## Execution Instructions

### 1. Prerequisites
Ensure you have the following installed:
* GCC Compiler (`gcc`)
* Python 3 (`python3`) with libraries: `pandas`, `matplotlib`
* Linux utilities: `make`, `top`, `taskset`

### 2. Compilation
Run the following command to clean previous builds and compile new executables:
```bash
make clean
make

### 3. Running Part C (Base Experiment)
Execute the shell script to run the default 2-worker configuration for all workloads:
```bash
chmod +x MT25178_Part_C_shell.sh
./MT25178_Part_C_shell.sh

Output is saved to MT25178_Part_C_CSV.csv .

### 4. Running Part D (Scaling Experiment)
Execute the scaling script to run experiments with 2, 3, 4, 5 (Processes) and 2..8 (Threads) workers:
```bash
chmod +x MT25178_Part_D_shell.sh
./MT25178_Part_D_shell.sh

Output is saved to MT25178_Part_D_CSV.csv .


### 5. Generating Plots

Run the Python script to visualize the results from Part D:

* python3 plot_results.py

Generates the four .png files listed above.

# AI Usage Declaration
In compliance with the assignment instructions, I declare the use of AI tools (Gemini 3 Pro) for assistance with the following components:

* Bash Automation: Logic for tracking child process PIDs and correctly parsing specific columns from the top command output using awk.

* Python Plotting: Boilerplate code for matplotlib to generate line graphs and handle CSV file parsing with pandas.

* Memory Optimization: Designing the run_mem_worker function to allocate a large buffer (visibility) while writing to small chunks (speed), ensuring experiments run within a reasonable timeframe.

All generated code has been reviewed, tested, and fully understood by me.
