#!/bin/bash

CSV_FILE="MT25011_Part_C_CSV.csv"

PROGRAMS=("process" "thread")
WORKERS=("cpu" "mem" "io")

echo "Program+Function,CPU%,Time(s),Process_Write_kBps,IO_Level" > $CSV_FILE

echo
echo "==================== PART C RESULTS ==========================="
printf "%-20s %-10s %-10s %-20s %-10s\n" \
  "Program+Function" "CPU(%)" "Time(s)" "Write_kB/s" "IO"
echo "-----------------------------------------------------------------------"

for prog in "${PROGRAMS[@]}"; do
  for work in "${WORKERS[@]}"; do

    # Run program pinned to CPU 0 and measure time
    /usr/bin/time -f "%e" -o time.txt \
      taskset -c 0 ./$prog $work &

    PID=$!

    # Capture per-process disk I/O
    pidstat -d -p $PID 1 2 > pidstat.txt

    sleep 1

    CPU=$(top -b -n 1 -p $PID | awk 'NR>7 {sum+=$9} END {print sum+0}')

    wait $PID
    TIME=$(cat time.txt)

    # Extract process write KB/s
    WRITE_IO=$(awk '/Average/ {print $7}' pidstat.txt)
    WRITE_IO=${WRITE_IO:-0}

    if (( $(echo "$WRITE_IO > 0" | bc -l) )); then
        IO_LEVEL="High"
    else
        IO_LEVEL="Low"
    fi

    printf "%-20s %-10.2f %-10.2f %-20.2f %-10s\n" \
      "$prog+$work" "$CPU" "$TIME" "$WRITE_IO" "$IO_LEVEL"

    echo "$prog+$work,$CPU,$TIME,$WRITE_IO,$IO_LEVEL" >> $CSV_FILE

  done
done

echo "-----------------------------------------------------------------------"
echo "Results saved to $CSV_FILE"
