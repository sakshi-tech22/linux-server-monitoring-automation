#!/bin/bash

set -Eeuo pipefail

THRESHOLD=80
TEST_MODE="${TEST_MODE:-false}"

if [[ "$TEST_MODE" == "true" ]]; then
    CPU_USAGE=95
else
    CPU_USAGE=$(top -bn1 | awk -F'[, ]+' '/Cpu\(s\)/ {
        for (i=1; i<=NF; i++) {
            if ($i == "id") {
                print 100-$(i-1)
                exit
            }
        }
    }')

    CPU_USAGE=${CPU_USAGE%.*}
fi

echo "=================================="
echo "        CPU LOAD MONITOR"
echo "=================================="

echo "Current CPU usage: ${CPU_USAGE}%"
echo "Warning threshold: ${THRESHOLD}%"

if (( CPU_USAGE >= THRESHOLD )); then
    echo "WARNING: CPU usage is HIGH!"
else
    echo "OK: CPU usage is within safe limits."
fi
