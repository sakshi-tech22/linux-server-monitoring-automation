#!/usr/bin/env python3

import os
import time
import socket
import logging
import psutil
from datetime import datetime
from pathlib import Path

PROJECT_DIR = Path.home() / "linux-server-monitoring-automation"
LOG_DIR = PROJECT_DIR / "logs"
LOG_DIR.mkdir(parents=True, exist_ok=True)

LOG_FILE = LOG_DIR / "python_system_monitor.log"

CPU_THRESHOLD = 80
MEMORY_THRESHOLD = 80
DISK_THRESHOLD = 80

logging.basicConfig(
    filename=LOG_FILE,
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s"
)


def monitor_system():
    print("=" * 45)
    print("       PYTHON SYSTEM MONITOR")
    print("=" * 45)

    hostname = socket.gethostname()
    cpu_usage = psutil.cpu_percent(interval=1)
    memory_usage = psutil.virtual_memory().percent
    disk_usage = psutil.disk_usage("/").percent
    uptime = time.time() - psutil.boot_time()

    uptime_hours = uptime / 3600

    print(f"Hostname: {hostname}")
    print(f"Timestamp: {datetime.now()}")
    print(f"CPU Usage: {cpu_usage}%")
    print(f"Memory Usage: {memory_usage}%")
    print(f"Disk Usage: {disk_usage}%")
    print(f"System Uptime: {uptime_hours:.2f} hours")

    metrics = {
        "CPU": (cpu_usage, CPU_THRESHOLD),
        "Memory": (memory_usage, MEMORY_THRESHOLD),
        "Disk": (disk_usage, DISK_THRESHOLD),
    }

    for name, (usage, threshold) in metrics.items():
        if usage >= threshold:
            message = f"WARNING: {name} usage is HIGH: {usage}%"
            print(message)
            logging.warning(message)
        else:
            message = f"OK: {name} usage is normal: {usage}%"
            print(message)
            logging.info(message)

    logging.info(
        "Monitoring completed | Hostname=%s | Uptime=%.2f hours",
        hostname,
        uptime_hours
    )

    print("\nMonitoring completed successfully.")
    print(f"Log saved to: {LOG_FILE}")


if __name__ == "__main__":
    try:
        monitor_system()
    except Exception:
        logging.exception("Monitoring script failed")
        raise
