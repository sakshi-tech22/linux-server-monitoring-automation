#!/bin/bash

set -Eeuo pipefail

THRESHOLD=80
TEST_MODE="${TEST_MODE:-false}"

if [[ "$TEST_MODE" == "true" ]]; then
    MEMORY_USAGE=90
else
    MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')
fi

echo "=================================="
echo "      MEMORY USAGE MONITOR"
echo "=================================="

echo "Current memory usage: ${MEMORY_USAGE}%"
echo "Warning threshold: ${THRESHOLD}%"

if (( MEMORY_USAGE >= THRESHOLD )); then
    echo "WARNING: Memory usage is HIGH!"
else
    echo "OK: Memory usage is within safe limits."
fi
