# Linux Server Monitoring and Automation

## Overview
A Linux server monitoring and automation project using Ubuntu, Bash, Python, Prometheus, Grafana, Alertmanager, and Docker.

## Technology Stack
- Ubuntu Linux (WSL 2)
- Bash and Python
- Docker Compose
- Prometheus and Node Exporter
- Grafana
- Alertmanager
- cron and logrotate

## Features
- CPU, memory, disk, and network monitoring
- Automated system health checks
- Bash and Python monitoring scripts
- Automated backups and restore testing
- Log rotation and cron scheduling
- Prometheus metrics collection
- Grafana dashboards
- Four Prometheus alert rules
- Alertmanager webhook integration
- Troubleshooting runbook

## Architecture
Node Exporter exposes system metrics. Prometheus collects metrics and evaluates alert rules. Grafana displays dashboards. Alertmanager sends alerts to a Python webhook receiver.

## Start
```bash
docker compose up -d
docker compose ps
