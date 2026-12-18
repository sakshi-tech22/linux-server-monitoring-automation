# Linux Server Monitoring and Automation

A complete monitoring stack for a Linux server, built with Prometheus, Grafana and Alertmanager running in Docker, plus Bash and Python scripts for health checks, alerting and backups.

Runs 100% locally and free, on Ubuntu (WSL 2) with Docker.

## What It Does

- Collects CPU, memory, disk and network metrics from a Linux server using **Node Exporter**.
- Stores them in **Prometheus** and shows them on a **Grafana** dashboard.
- Evaluates **4 alert rules** and sends alerts through **Alertmanager** to a Python webhook receiver.
- Includes **Bash and Python scripts** for health checks, threshold alerts and backups.
- Includes a **log rotation** config and a **troubleshooting runbook**.

## Architecture

```mermaid
flowchart LR
    NE[Node Exporter<br/>Linux server metrics] -->|scraped every 15s| P[Prometheus]
    P -->|dashboards| G[Grafana]
    P -->|evaluates alert rules| AM[Alertmanager]
    AM -->|webhook| R[Python alert receiver<br/>Flask]
```

Node Exporter runs on the Linux server itself. Prometheus, Grafana, Alertmanager and the alert receiver run as Docker containers with Docker Compose.

## Technology Stack

- Ubuntu Linux (WSL 2)
- Bash and Python (psutil, Flask)
- Docker and Docker Compose
- Prometheus and Node Exporter
- Grafana (dashboard provisioned from code)
- Alertmanager
- logrotate

## Results and Testing

### Grafana dashboard: CPU, memory, disk and network

![Grafana dashboard](grafana-dashboard.png)

### Prometheus is scraping both targets (UP)

![Prometheus targets](prometheus-targets.png)

### 4 alert rules loaded, all healthy

![Alerts inactive](prometheus-alerts-inactive.png)

### Alert test: I stopped Node Exporter on purpose

The `NodeExporterDown` rule fired after the server stopped reporting.

![Alert firing](prometheus-alert-firing.png)

### The alert reached the webhook, then resolved after restart

Prometheus detected the failure, Alertmanager delivered it to the Python webhook receiver, and a `resolved` message arrived when Node Exporter was started again.

![Webhook received](alert-delivered-webhook.png)

## Alert Rules

| Alert | Condition | For | Severity |
|---|---|---|---|
| `HighCPUUsage` | CPU usage above 80% | 2 min | warning |
| `HighMemoryUsage` | Memory usage above 80% | 2 min | warning |
| `HighDiskUsage` | Root disk usage above 80% | 2 min | warning |
| `NodeExporterDown` | Node Exporter cannot be scraped | 1 min | critical |

## Scripts

| Script | What it does |
|---|---|
| `scripts/system_health.sh` | Prints uptime, memory, disk and CPU load, and logs the result |
| `scripts/cpu_alert.sh` | Warns when CPU usage is 80% or more |
| `scripts/memory_alert.sh` | Warns when memory usage is high |
| `scripts/disk_alert.sh` | Warns when disk usage is high |
| `scripts/run_all_checks.sh` | Runs the disk, memory and CPU checks and logs the output |
| `scripts/backup.sh` | Creates a timestamped `.tar.gz` backup and verifies the archive |
| `python/system_monitor.py` | Reads CPU, memory, disk and uptime with psutil and logs warnings |
| `python/alert_receiver.py` | Flask webhook that receives and logs alerts from Alertmanager |

The Bash scripts use `set -Eeuo pipefail`. `cpu_alert.sh` has a `TEST_MODE=true` option to simulate high CPU:

```bash
TEST_MODE=true ./scripts/cpu_alert.sh
```

## Getting Started

**Requirements:** Ubuntu (or WSL 2 Ubuntu), Docker with Docker Compose, and Node Exporter.

1. Clone the repository into your home folder:

```bash
git clone https://github.com/sakshi-tech22/linux-server-monitoring-automation.git ~/linux-server-monitoring-automation
cd ~/linux-server-monitoring-automation
```

2. Install and start Node Exporter:

```bash
sudo apt update
sudo apt install -y prometheus-node-exporter
sudo systemctl enable --now prometheus-node-exporter
```

3. Find your server's IP address and put it in `prometheus/prometheus.yml` under the `node-exporter` target (it is currently set to `172.27.184.68:9100`):

```bash
hostname -I
```

4. Start the stack:

```bash
docker compose up -d
docker compose ps
```

5. Open the tools:

| Tool | Address |
|---|---|
| Grafana | http://localhost:3001 |
| Prometheus | http://localhost:9090 |
| Alertmanager | http://localhost:9093 |

Grafana login: user `admin`, password `admin123`. This is for local use only. Change it before using this anywhere else. The dashboard is called **Linux Server Monitoring**.

## Test the Alerts Yourself

Stop Node Exporter and wait about two minutes:

```bash
sudo systemctl stop prometheus-node-exporter
```

Watch `NodeExporterDown` fire at http://localhost:9090/alerts, then check the webhook receiver:

```bash
docker logs alert-receiver --tail 10
```

Start it again and wait for the `resolved` message:

```bash
sudo systemctl start prometheus-node-exporter
```

## Project Structure

```text
linux-server-monitoring-automation/
├── alertmanager/alertmanager.yml
├── docs/troubleshooting-runbook.md
├── grafana/
│   ├── dashboards/linux-server-dashboard.json
│   └── provisioning/
│       ├── dashboards/dashboard.yml
│       └── datasources/prometheus.yml
├── monitoring/logrotate.conf
├── prometheus/
│   ├── prometheus.yml
│   └── rules/alert_rules.yml
├── python/
│   ├── alert_receiver.py
│   └── system_monitor.py
├── scripts/
├── Dockerfile.alert-receiver
├── docker-compose.yml
└── README.md
```

## Troubleshooting

A runbook for common problems (high disk, memory and CPU, and what to check first) is in [docs/troubleshooting-runbook.md](docs/troubleshooting-runbook.md).

## Known Limitations and Future Improvements

- The Node Exporter address in `prometheus.yml` is a WSL IP address and can change after a restart. Update it with `hostname -I` if the target shows DOWN.
- Grafana uses a default password for local use.
- Alerts go to a local webhook only. Email or Slack notifications could be added.
- Monitoring a single server. Several servers could be added as extra targets.
- Container image versions use `latest` and could be pinned.

## Learning Outcomes

- Linux administration and Bash scripting
- Python scripting for system monitoring
- Running a monitoring stack with Docker Compose
- Writing Prometheus queries and alert rules
- Building Grafana dashboards and provisioning them from code
- Alert routing with Alertmanager and webhooks
- Writing a troubleshooting runbook
