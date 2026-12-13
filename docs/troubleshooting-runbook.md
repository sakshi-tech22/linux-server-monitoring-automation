# Linux Server Troubleshooting Runbook

## 1. High Disk Usage

### Symptoms
- Disk usage exceeds 80%.
- Prometheus triggers `HighDiskUsage`.
- Applications may fail to write files.

### Diagnosis
```bash
df -h
du -sh ~/linux-server-monitoring-automation/*
```

### Resolution
- Identify large files and unnecessary logs.
- Remove only files confirmed to be safe to delete.
- Check disk usage again.

```bash
df -h /
```

## 2. High Memory Usage

### Symptoms
- Memory usage exceeds 80%.
- System becomes slow.
- Prometheus triggers `HighMemoryUsage`.

### Diagnosis
```bash
free -h
ps aux --sort=-%mem | head
```

### Resolution
- Identify processes consuming excessive memory.
- Investigate unnecessary processes.
- Restart an affected application only when appropriate.

## 3. High CPU Usage

### Symptoms
- CPU usage exceeds 80%.
- Applications respond slowly.
- Prometheus triggers `HighCPUUsage`.

### Diagnosis
```bash
top
htop
ps aux --sort=-%cpu | head
```

### Resolution
- Identify the process consuming excessive CPU.
- Investigate its logs and workload.
- Restart the affected service only after investigation.

## 4. Node Exporter Down

### Symptoms
- Prometheus triggers `NodeExporterDown`.
- Node Exporter target shows DOWN.

### Diagnosis
```bash
sudo systemctl status prometheus-node-exporter
curl http://localhost:9100/metrics
```

### Resolution
```bash
sudo systemctl restart prometheus-node-exporter
sudo systemctl status prometheus-node-exporter
```

Check the Prometheus targets page:

http://localhost:9090/targets

## 5. Prometheus Down

### Symptoms
- Prometheus web interface is unavailable.
- Grafana cannot retrieve metrics.

### Diagnosis
```bash
docker compose ps
docker compose logs prometheus
```

### Resolution
```bash
docker compose restart prometheus
curl http://localhost:9090/-/healthy
```

## 6. Grafana Down

### Symptoms
- Grafana dashboard does not load.
- Metrics panels show errors.

### Diagnosis
```bash
docker compose ps
docker compose logs grafana
```

### Resolution
```bash
docker compose restart grafana
```

Open:

http://localhost:3001

## 7. Alertmanager Down

### Symptoms
- Alerts are not being delivered.
- Alertmanager health check fails.

### Diagnosis
```bash
docker compose logs alertmanager
curl http://localhost:9093/-/healthy
```

### Resolution
```bash
docker compose restart alertmanager
```

Check active alerts:

```bash
curl http://localhost:9093/api/v2/alerts
```

## 8. Alert Receiver Not Receiving Alerts

### Symptoms
- Alertmanager receives alerts.
- Webhook receiver does not log alert messages.

### Diagnosis
```bash
docker compose logs alert-receiver
curl http://localhost:5001/health
```

### Resolution
```bash
docker compose restart alert-receiver
docker compose logs --since=5m alert-receiver
```

Verify the receiver URL in `alertmanager/alertmanager.yml`.

## 9. Cron Jobs Not Running

### Symptoms
- Scheduled monitoring scripts do not execute.
- Monitoring logs are not updated.

### Diagnosis
```bash
crontab -l
systemctl status cron
journalctl -u cron --since "30 minutes ago"
```

### Resolution
```bash
sudo systemctl restart cron
```

Verify that script paths and executable permissions are correct.

## 10. Backup and Restore Problems

### Diagnosis
```bash
ls -lh ~/linux-server-monitoring-automation/backups
```

Verify an archive:

```bash
tar -tzf ~/linux-server-monitoring-automation/backups/project_backup_YYYYMMDD_HHMMSS.tar.gz
```

### Restore
```bash
mkdir -p ~/backup-restore-test
tar -xzf /path/to/backup.tar.gz -C ~/backup-restore-test
```

Check the extracted files before using the restored project.

## Operational Best Practices

- Check logs before restarting services.
- Verify configuration changes before applying them.
- Keep backups before making major changes.
- Monitor CPU, memory, and disk usage.
- Avoid deleting files without checking their purpose.
- Verify service health after every recovery action.
- Document incidents and their resolutions.

## Project Environment

- Operating System: Ubuntu on WSL 2
- Automation: Bash and Python
- Metrics: Prometheus and Node Exporter
- Dashboards: Grafana
- Alerting: Alertmanager
- Scheduling: cron
- Log Management: logrotate
- Containers: Docker Compose

**Note:** Monitoring currently covers the Ubuntu WSL environment, not the entire Windows host.
