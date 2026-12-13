#!/bin/bash

set -Eeuo pipefail

THRESHOLD=80

# Set TEST_MODE=true to simulate high disk usage
TEST_MODE="${TEST_MODE:-false}"

if [[ "$TEST_MODE" == "true" ]]; then
    DISK_USAGE=85
else
    DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')
fi

echo "=================================="
echo "       DISK SPACE MONITOR"
echo "=================================="

echo "Current disk usage: ${DISK_USAGE}%"
echo "Warning threshold: ${THRESHOLD}%"

if (( DISK_USAGE >= THRESHOLD )); then
    echo "WARNING: Disk usage is HIGH!"
else
    echo "OK: Disk usage is within safe limits."
fi
