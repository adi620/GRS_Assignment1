#!/bin/bash

OUTCSV="MT25011_Part_C_CSV.csv"
echo "Program,Function,CPU%,Time(s),Mem(MB),Read_KB_s,Write_KB_s,IO" > "$OUTCSV"

printf "==================== PART C RESULTS ===========================\n"
printf "%-18s %-7s %-7s %-9s %-11s %-11s %-5s\n" \
       "Program+Function" "CPU(%)" "Time(s)" "Mem(MB)" "Read(KB/s)" "Write(KB/s)" "IO"
printf "%s\n" "--------------------------------------------------------------------------"

run_and_measure() {
    PROG=$1
    FUNC=$2

    echo "Running $PROG + $FUNC"

    START_TIME=$(date +%s)

    taskset -c 0 ./$PROG $FUNC &
    PROG_PID=$!

    sleep 1

    CHILD_PIDS=$(pgrep -P $PROG_PID)

    if [ -z "$CHILD_PIDS" ]; then
        PIDS="$PROG_PID"      # thread version
    else
        PIDS="$CHILD_PIDS"   # process version
    fi

    CPU_SUM=0
    MEM_SUM=0
    SAMPLES=0

    # ---- SAFE IO START COUNTERS ----
    READ_START=$(awk '
        /read_bytes/ {sum += $2}
        END {print sum+0}
    ' /proc/$PIDS/io 2>/dev/null)

    WRITE_START=$(awk '
        /write_bytes/ {sum += $2}
        END {print sum+0}
    ' /proc/$PIDS/io 2>/dev/null)

    while ps -p $PROG_PID > /dev/null; do
        SAMPLE_CPU=0
        SAMPLE_MEM=0

        for PID in $PIDS; do
            CPU=$(top -b -n1 -p $PID | awk 'NR>7 {print $9}')
            CPU=${CPU:-0}
            SAMPLE_CPU=$(echo "$SAMPLE_CPU + $CPU" | bc)

            MEM=$(awk '/VmRSS/ {print $2}' /proc/$PID/status 2>/dev/null)
            MEM=${MEM:-0}
            SAMPLE_MEM=$(echo "$SAMPLE_MEM + $MEM" | bc)
        done

        CPU_SUM=$(echo "$CPU_SUM + $SAMPLE_CPU" | bc)
        MEM_SUM=$(echo "$MEM_SUM + $SAMPLE_MEM" | bc)
        SAMPLES=$((SAMPLES + 1))

        sleep 1
    done

    END_TIME=$(date +%s)
    EXEC_TIME=$((END_TIME - START_TIME))
    [ "$EXEC_TIME" -le 0 ] && EXEC_TIME=1

    # ---- SAFE IO END COUNTERS ----
    READ_END=$(awk '
        /read_bytes/ {sum += $2}
        END {print sum+0}
    ' /proc/$PIDS/io 2>/dev/null)

    WRITE_END=$(awk '
        /write_bytes/ {sum += $2}
        END {print sum+0}
    ' /proc/$PIDS/io 2>/dev/null)

    AVG_CPU=$(echo "scale=2; $CPU_SUM / $SAMPLES" | bc)
    AVG_MEM=$(echo "scale=2; ($MEM_SUM / $SAMPLES) / 1024" | bc)

    READ_DELTA=$(echo "$READ_END - $READ_START" | bc)
    WRITE_DELTA=$(echo "$WRITE_END - $WRITE_START" | bc)

    # Clamp negatives
    if (( $(echo "$READ_DELTA < 0" | bc) )); then READ_DELTA=0; fi
    if (( $(echo "$WRITE_DELTA < 0" | bc) )); then WRITE_DELTA=0; fi

    READ_KB_S=$(echo "scale=2; $READ_DELTA / $EXEC_TIME / 1024" | bc)
    WRITE_KB_S=$(echo "scale=2; $WRITE_DELTA / $EXEC_TIME / 1024" | bc)

    IO_CLASS="Low"
    if (( $(echo "$WRITE_KB_S > 100" | bc) )); then
        IO_CLASS="High"
    fi

    printf "%-18s %-7s %-7s %-9s %-11s %-11s %-5s\n" \
        "$PROG+$FUNC" "$AVG_CPU" "$EXEC_TIME" "$AVG_MEM" "$READ_KB_S" "$WRITE_KB_S" "$IO_CLASS"

    echo "$PROG,$FUNC,$AVG_CPU,$EXEC_TIME,$AVG_MEM,$READ_KB_S,$WRITE_KB_S,$IO_CLASS" >> "$OUTCSV"
}

run_and_measure process cpu
run_and_measure process mem
run_and_measure process io
run_and_measure thread cpu
run_and_measure thread mem
run_and_measure thread io

printf "%s\n" "--------------------------------------------------------------------------"
echo "Results saved to $OUTCSV"
