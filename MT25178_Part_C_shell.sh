#!/bin/bash

# Output file
OUTPUT_FILE="MT25178_Part_C_CSV.csv"

# Write CSV Header
echo "Program,Workload,Run_ID,Real_Time(s),CPU_Usage(%),Mem_Usage(%)" > $OUTPUT_FILE

echo "Starting Experiments..."
echo "------------------------------------------------"

# Function to run a single experiment
run_test() {
    PROG=$1
    WORKLOAD=$2
    RUN_ID=$3

    echo "Running $PROG with $WORKLOAD (Run #$RUN_ID)..."

    # Start the program in the background, pinned to CPU 0
    # We capture the PID of the command we just started
    taskset -c 0 ./$PROG $WORKLOAD > /dev/null &
    PARENT_PID=$!

    # Variables to accumulate stats
    MAX_CPU=0.0
    MAX_MEM=0.0
    
    # Record start time
    START_TIME=$(date +%s.%N)

    # Monitoring Loop
    # kill -0 checks if the process is still running without actually killing it
    while kill -0 $PARENT_PID 2> /dev/null; do
        
        # 1. IDENTIFY PIDS
        # Program A spawns children, so we need to find them.
        # pgrep -P finds child processes of the parent.
        CHILDREN=$(pgrep -P $PARENT_PID)
        
        # Combine Parent PID and Child PIDs into a list (e.g., "1234 1235 1236")
        ALL_PIDS="$PARENT_PID $CHILDREN"
        
        # Convert spaces to commas for the top command (e.g., "1234,1235,1236")
        PID_LIST=$(echo $ALL_PIDS | tr ' ' ',')
        
        # 2. CAPTURE STATS
        # top -b -n 1 -p ... : Batch mode, 1 iteration, specific PIDs
        # tail -n +8 : Skips the first 7 lines of top output (headers)
        # awk ... : Sums up column 9 (CPU) and column 10 (MEM) for all rows found
        STATS=$(top -b -n 1 -p $PID_LIST 2>/dev/null | tail -n +8 | awk '{cpu+=$9; mem+=$10} END {print cpu, mem}')
        
        # 3. PROCESS DATA
        if [ ! -z "$STATS" ]; then
            CURr_CPU=$(echo $STATS | awk '{print $1}')
            CURr_MEM=$(echo $STATS | awk '{print $2}')
            
            # Handle empty returns (if process exited exactly when top ran)
            if [ -z "$CURr_CPU" ]; then CURr_CPU=0; fi
            if [ -z "$CURr_MEM" ]; then CURr_MEM=0; fi

            # Update Max values using python for float comparison
            MAX_CPU=$(python3 -c "print(max($MAX_CPU, $CURr_CPU))")
            MAX_MEM=$(python3 -c "print(max($MAX_MEM, $CURr_MEM))")
        fi
        
        # Sample every 0.5 seconds
        sleep 0.5
    done

    # Record end time
    END_TIME=$(date +%s.%N)
    
    # Calculate duration
    DURATION=$(python3 -c "print(round($END_TIME - $START_TIME, 4))")

    echo "  -> Finished in ${DURATION}s. Peak CPU: ${MAX_CPU}%, Peak Mem: ${MAX_MEM}%"

    # Save to CSV
    echo "$PROG,$WORKLOAD,$RUN_ID,$DURATION,$MAX_CPU,$MAX_MEM" >> $OUTPUT_FILE
}

# ----------------------------------------
# Main Execution Loop
# ----------------------------------------

# Recompile to ensure latest version
make clean > /dev/null
make > /dev/null

# 1. Program A (Processes)
for workload in cpu mem io; do
    run_test "programA" $workload 1
done

# 2. Program B (Threads)
for workload in cpu mem io; do
    run_test "programB" $workload 1
done

echo "------------------------------------------------"
echo "Experiments Completed. Data saved to $OUTPUT_FILE"
