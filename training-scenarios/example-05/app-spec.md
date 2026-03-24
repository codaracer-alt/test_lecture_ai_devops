# Application Deployment Specification

## Application: "order-service"

A microservice that processes customer orders. Must run on Kubernetes (participants will validate YAML locally — no cluster needed).

### Container Details
- Image: `ghcr.io/example/order-service:1.4.2`
- Container port: 8080 (HTTP API)
- Metrics port: 9090 (Prometheus metrics)
- Runs as non-root user (UID 1000)

### Deployment Requirements
- 3 replicas in production
- Rolling update strategy: maxSurge 1, maxUnavailable 0
- Pod anti-affinity: prefer spreading across nodes
- Graceful shutdown period: 30 seconds

### Resource Requirements
- CPU request: 250m, limit: 500m
- Memory request: 256Mi, limit: 512Mi

### Health Checks
- Liveness probe: HTTP GET `/healthz` on port 8080, initial delay 10s, period 15s
- Readiness probe: HTTP GET `/ready` on port 8080, initial delay 5s, period 10s
- Startup probe: HTTP GET `/healthz` on port 8080, failure threshold 30, period 5s

### Configuration
- Environment variables from ConfigMap:
  - `LOG_LEVEL=info`
  - `ORDER_QUEUE_URL=amqp://rabbitmq:5672`
  - `CACHE_TTL=300`
- Secrets:
  - `DB_CONNECTION_STRING` (from Secret `order-db-credentials`)
  - `API_KEY` (from Secret `order-api-key`)

### Networking
- ClusterIP Service on port 80, target port 8080
- Ingress on path `/api/orders` with TLS

### Autoscaling
- HPA: min 3, max 10 replicas
- Scale on CPU > 70% and memory > 80%
- Scale-down stabilization: 5 minutes

### Pod Disruption Budget
- minAvailable: 2
