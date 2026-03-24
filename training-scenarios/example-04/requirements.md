# Infrastructure Requirements – Web Application Platform

## Overview
Provision infrastructure for a three-tier web application using Docker containers on a single VM. Since we have no cloud subscription, all Terraform will target the **Docker provider** (locally available).

## Architecture (Docker-based, local)

### Network Layer
- Create a Docker network named `webapp-net` (bridge driver)
- Create a separate Docker network named `db-net` for database isolation

### Frontend Tier
- Nginx container serving as reverse proxy
- Image: `nginx:1.25-alpine`
- Expose port 8080 on the host
- Mount a custom `nginx.conf` from a local volume
- Connected to `webapp-net`

### Application Tier
- Python application container
- Image: `python:3.11-slim` (placeholder — would be custom in production)
- Environment variables: `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`
- Connected to both `webapp-net` and `db-net`
- Health check: HTTP GET on port 8000 every 30 seconds
- Deploy 2 replicas (two containers with different names)

### Database Tier
- PostgreSQL container
- Image: `postgres:16-alpine`
- Persistent volume for `/var/lib/postgresql/data`
- Environment variables for initial database, user, password
- Connected to `db-net` only (not directly accessible from frontend)
- Resource limits: 512MB memory

### Monitoring
- Container running `prom/prometheus:latest`
- Mount a `prometheus.yml` config file
- Expose port 9090 on the host
- Connected to `webapp-net`

## Requirements
- All passwords should be passed as Terraform variables (marked sensitive)
- Use `terraform.tfvars` for non-sensitive defaults
- Output the frontend URL and Prometheus URL
- Use locals for common labels/tags applied to all containers
