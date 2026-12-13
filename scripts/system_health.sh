#!/bin/bash

set -Eeuo pipefail

PROJECT_DIR="$HOME/linux-server-monitoring-automation"
LOG_DIR="$PROJECT_DIR/logs"

mkdir -p "$LOG_DIR"

LOG_FILE="$LOG_DIR/system_health.log"

{
    echo "=================================="
    echo "       LINUX SERVER HEALTH"
    echo "=================================="

    echo "Date: $(date)"
    echo "Hostname: $(hostname)"

    echo
    echo "----- UPTIME -----"
    uptime

    echo
    echo "----- MEMORY USAGE -----"
    free -h

    echo
    echo "----- DISK USAGE -----"
    df -h /

    echo
    echo "----- CPU LOAD -----"
    cat /proc/loadavg

    echo
    echo "Health check completed successfully."
    echo
} | tee -a "$LOG_FILE"
