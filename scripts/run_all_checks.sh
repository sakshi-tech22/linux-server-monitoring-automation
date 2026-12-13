#!/bin/bash

set -Eeuo pipefail

PROJECT_DIR="$HOME/linux-server-monitoring-automation"
LOG_DIR="$PROJECT_DIR/logs"

mkdir -p "$LOG_DIR"

LOG_FILE="$LOG_DIR/monitoring_checks.log"

{
    echo "======================================"
    echo "       SYSTEM MONITORING CHECKS"
    echo "======================================"

    echo "Date: $(date)"
    echo "Hostname: $(hostname)"

    echo
    echo "========== DISK CHECK =========="
    "$PROJECT_DIR/scripts/disk_alert.sh"

    echo
    echo "========== MEMORY CHECK =========="
    "$PROJECT_DIR/scripts/memory_alert.sh"

    echo
    echo "========== CPU CHECK =========="
    "$PROJECT_DIR/scripts/cpu_alert.sh"

    echo
    echo "All monitoring checks completed."
    echo
} 2>&1 | tee -a "$LOG_FILE"
