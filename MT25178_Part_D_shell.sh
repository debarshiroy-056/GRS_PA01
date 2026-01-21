#!/bin/bash

OUTPUT_FILE="MT25178_Part_D_CSV.csv"
# CSV Header
echo "Program,Workload,Workers,Real_Time(s),CPU_Usage(%),Mem_Usage(%)" > $OUTPUT_FILE

echo "Starting Scaling Experiments (Part D)..."
echo "------------------------------------------------"

# Function to run scaling test (with child process tracking)
run_scaling_test() {
    PROG=$1
    WORKLOAD=$2
    WORKERS=$3

    echo "Running $PROG ($WORKLOAD) with $WORKERS workers..."

    # Start program pinned to CPU 0
    taskset -c 0 ./$PROG $WORKLOAD $WORKERS > /dev/null &
    PARENT_PID=$!

    MAX_CPU=0.0
    MAX_MEM=0.0
    START_TIME=$(date +%s.%N)

    # Monitor Loop
    while kill -0 $PARENT_PID 2> /dev/null; do
        # Identify all PIDs (Parent + Children)
        CHILDREN=$(pgrep -P $PARENT_PID)
        ALL_PIDS="$PARENT_PID $CHILDREN"
        PID_LIST=$(echo $ALL_PIDS | tr ' ' ',')
        
        # Capture Stats (Summing up children)
        STATS=$(top -b -n 1 -p $PID_LIST 2>/dev/null | tail -n +8 | awk '{cpu+=$9; mem+=$10} END {print cpu, mem}')
        
        if [ ! -z "$STATS" ]; then
            CURr_CPU=$(echo $STATS | awk '{print $1}')
            CURr_MEM=$(echo $STATS | awk '{print $2}')
            
            if [ -z "$CURr_CPU" ]; then CURr_CPU=0; fi
            if [ -z "$CURr_MEM" ]; then CURr_MEM=0; fi

            MAX_CPU=$(python3 -c "print(max($MAX_CPU, $CURr_CPU))")
            MAX_MEM=$(python3 -c "print(max($MAX_MEM, $CURr_MEM))")
        fi
        sleep 0.5
    done

    END_TIME=$(date +%s.%N)
    DURATION=$(python3 -c "print(round($END_TIME - $START_TIME, 4))")

    echo "  -> Workers: $WORKERS | Time: ${DURATION}s | CPU: ${MAX_CPU}% | Mem: ${MAX_MEM}%"
    echo "$PROG,$WORKLOAD,$WORKERS,$DURATION,$MAX_CPU,$MAX_MEM" >> $OUTPUT_FILE
}

# Ensure everything is compiled
make clean > /dev/null
make > /dev/null

# 1. Scaling Processes (Program A) - 2 to 5 workers
# Testing CPU and MEM workloads
for workers in {2..5}; do
    run_scaling_test "programA" "cpu" $workers
    run_scaling_test "programA" "mem" $workers
    run_scaling_test "programA" "io" $workers
done

# 2. Scaling Threads (Program B) - 2 to 8 workers
for workers in {2..8}; do
    run_scaling_test "programB" "cpu" $workers
    run_scaling_test "programB" "mem" $workers
    run_scaling_test "programB" "io" $workers
done

echo "Scaling experiments done. Results in $OUTPUT_FILE"
