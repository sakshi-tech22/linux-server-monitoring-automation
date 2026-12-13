
#!/bin/bash

set -Eeuo pipefail

PROJECT_DIR="$HOME/linux-server-monitoring-automation"
BACKUP_DIR="$PROJECT_DIR/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/project_backup_$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "=================================="
echo "       PROJECT BACKUP"
echo "=================================="

echo "Starting backup..."

tar -czf "$BACKUP_FILE" \
    --exclude="linux-server-monitoring-automation/backups" \
    --exclude="linux-server-monitoring-automation/logs" \
    -C "$(dirname "$PROJECT_DIR")" \
    "$(basename "$PROJECT_DIR")"

if tar -tzf "$BACKUP_FILE" >/dev/null && [[ -s "$BACKUP_FILE" ]]; then
    echo "Backup completed and archive verified!"
    echo "Backup file: $BACKUP_FILE"
    du -h "$BACKUP_FILE"
else
    echo "ERROR: Backup verification failed!"
    exit 1
fi

