# Platform Stack — Container Infrastructure
# Maintained by: platform-team
# No documentation exists. Good luck.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# --- Locals ---

locals {
  project     = "webplatform"
  environment = "production"

  common_labels = {
    "project"     = local.project
    "environment" = local.environment
    "managed-by"  = "terraform"
  }

  api_replicas = 2

  backup_schedule = "0 2 * * *"
  backup_retention_days = 7

  traefik_labels = {
    "traefik.enable" = "true"
  }

  db_credentials = {
    user     = "platform_app"
    password = "kP9$mN2xR7vL"
    database = "platform_db"
  }

  redis_config = {
    maxmemory        = "256mb"
    maxmemory_policy = "allkeys-lru"
    timeout          = 300
  }

  grafana_config = {
    admin_user     = "admin"
    admin_password = "grafana_admin_2024"
  }
}

# --- Networks ---

resource "docker_network" "frontend" {
  name   = "${local.project}-frontend"
  driver = "bridge"
  labels {
    label = "project"
    value = local.project
  }
}

resource "docker_network" "backend" {
  name     = "${local.project}-backend"
  driver   = "bridge"
  internal = true
  labels {
    label = "project"
    value = local.project
  }
}

resource "docker_network" "monitoring" {
  name   = "${local.project}-monitoring"
  driver = "bridge"
  labels {
    label = "project"
    value = local.project
  }
}

# --- Volumes ---

resource "docker_volume" "postgres_data" {
  name = "${local.project}-postgres-data"
}

resource "docker_volume" "postgres_backups" {
  name = "${local.project}-postgres-backups"
}

resource "docker_volume" "redis_data" {
  name = "${local.project}-redis-data"
}

resource "docker_volume" "grafana_data" {
  name = "${local.project}-grafana-data"
}

resource "docker_volume" "loki_data" {
  name = "${local.project}-loki-data"
}

resource "docker_volume" "traefik_certs" {
  name = "${local.project}-traefik-certs"
}

# --- Traefik Reverse Proxy ---

resource "docker_image" "traefik" {
  name = "traefik:v2.11"
}

resource "docker_container" "traefik" {
  name  = "${local.project}-traefik"
  image = docker_image.traefik.image_id

  command = [
    "--api.insecure=true",
    "--providers.docker=true",
    "--providers.docker.exposedbydefault=false",
    "--providers.docker.network=${docker_network.frontend.name}",
    "--entrypoints.web.address=:80",
    "--entrypoints.websecure.address=:443",
    "--log.level=INFO",
    "--accesslog=true",
    "--metrics.prometheus=true",
    "--metrics.prometheus.entrypoint=metrics",
    "--entrypoints.metrics.address=:8082",
  ]

  dynamic "networks_advanced" {
    for_each = [docker_network.frontend.name, docker_network.monitoring.name]
    content {
      name = networks_advanced.value
    }
  }

  ports {
    internal = 80
    external = 80
  }

  ports {
    internal = 443
    external = 443
  }

  ports {
    internal = 8080
    external = 8080
  }

  volumes {
    host_path      = "/var/run/docker.sock"
    container_path = "/var/run/docker.sock"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.traefik_certs.name
    container_path = "/certs"
  }

  restart = "unless-stopped"

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- PostgreSQL ---

resource "docker_image" "postgres" {
  name = "postgres:16-alpine"
}

resource "docker_container" "postgres" {
  name  = "${local.project}-postgres"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.backend.name
    aliases = ["db", "postgres"]
  }

  env = [
    "POSTGRES_USER=${local.db_credentials.user}",
    "POSTGRES_PASSWORD=${local.db_credentials.password}",
    "POSTGRES_DB=${local.db_credentials.database}",
    "POSTGRES_INITDB_ARGS=--auth-host=scram-sha-256",
    "PGDATA=/var/lib/postgresql/data/pgdata",
  ]

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test         = ["CMD-SHELL", "pg_isready -U ${local.db_credentials.user} -d ${local.db_credentials.database}"]
    interval     = "10s"
    timeout      = "5s"
    retries      = 5
    start_period = "30s"
  }

  memory     = 512
  memory_swap = 512

  restart = "unless-stopped"

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- Database Backup Sidecar ---

resource "docker_image" "pg_backup" {
  name = "prodrigestivill/postgres-backup-local:16"
}

resource "docker_container" "db_backup" {
  name  = "${local.project}-db-backup"
  image = docker_image.pg_backup.image_id

  networks_advanced {
    name = docker_network.backend.name
  }

  env = [
    "POSTGRES_HOST=postgres",
    "POSTGRES_DB=${local.db_credentials.database}",
    "POSTGRES_USER=${local.db_credentials.user}",
    "POSTGRES_PASSWORD=${local.db_credentials.password}",
    "SCHEDULE=${local.backup_schedule}",
    "BACKUP_KEEP_DAYS=${local.backup_retention_days}",
    "BACKUP_KEEP_WEEKS=4",
    "BACKUP_KEEP_MONTHS=6",
    "HEALTHCHECK_PORT=8080",
  ]

  volumes {
    volume_name    = docker_volume.postgres_backups.name
    container_path = "/backups"
  }

  depends_on = [docker_container.postgres]

  restart = "unless-stopped"

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- Redis ---

resource "docker_image" "redis" {
  name = "redis:7-alpine"
}

resource "docker_container" "redis" {
  name  = "${local.project}-redis"
  image = docker_image.redis.image_id

  networks_advanced {
    name = docker_network.backend.name
    aliases = ["redis", "cache"]
  }

  command = [
    "redis-server",
    "--maxmemory", local.redis_config.maxmemory,
    "--maxmemory-policy", local.redis_config.maxmemory_policy,
    "--timeout", tostring(local.redis_config.timeout),
    "--appendonly", "yes",
    "--appendfsync", "everysec",
  ]

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }

  healthcheck {
    test         = ["CMD", "redis-cli", "ping"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 3
    start_period = "5s"
  }

  memory = 384

  restart = "unless-stopped"

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- API Service (multi-replica) ---

resource "docker_image" "api" {
  name = "mycompany/platform-api:3.2.1"
}

resource "docker_container" "api" {
  count = local.api_replicas
  name  = "${local.project}-api-${count.index}"
  image = docker_image.api.image_id

  dynamic "networks_advanced" {
    for_each = [docker_network.frontend.name, docker_network.backend.name]
    content {
      name = networks_advanced.value
    }
  }

  env = [
    "DATABASE_URL=postgresql://${local.db_credentials.user}:${local.db_credentials.password}@postgres:5432/${local.db_credentials.database}",
    "REDIS_URL=redis://redis:6379/0",
    "WORKER_ID=${count.index}",
    "LOG_FORMAT=json",
    "LOG_LEVEL=info",
    "CORS_ORIGINS=https://app.company.com,https://admin.company.com",
    "RATE_LIMIT=100/minute",
    "SESSION_TTL=3600",
  ]

  healthcheck {
    test         = ["CMD", "curl", "-f", "http://localhost:8000/health"]
    interval     = "15s"
    timeout      = "5s"
    retries      = 3
    start_period = "20s"
  }

  memory = 512

  restart = "unless-stopped"

  depends_on = [
    docker_container.postgres,
    docker_container.redis,
  ]

  dynamic "labels" {
    for_each = merge(
      local.common_labels,
      local.traefik_labels,
      {
        "traefik.http.routers.api.rule"                = "PathPrefix(`/api`)"
        "traefik.http.routers.api.entrypoints"         = "web"
        "traefik.http.services.api.loadbalancer.server.port" = "8000"
        "traefik.http.middlewares.api-ratelimit.ratelimit.average" = "100"
        "traefik.http.middlewares.api-ratelimit.ratelimit.burst"   = "50"
        "traefik.http.routers.api.middlewares"         = "api-ratelimit"
      }
    )
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- Loki (Log Aggregation) ---

resource "docker_image" "loki" {
  name = "grafana/loki:2.9.0"
}

resource "docker_container" "loki" {
  name  = "${local.project}-loki"
  image = docker_image.loki.image_id

  networks_advanced {
    name = docker_network.monitoring.name
    aliases = ["loki"]
  }

  networks_advanced {
    name = docker_network.backend.name
  }

  volumes {
    volume_name    = docker_volume.loki_data.name
    container_path = "/loki"
  }

  command = ["-config.file=/etc/loki/local-config.yaml"]

  healthcheck {
    test         = ["CMD-SHELL", "wget --quiet --tries=1 --output-document=- http://localhost:3100/ready || exit 1"]
    interval     = "15s"
    timeout      = "5s"
    retries      = 3
    start_period = "30s"
  }

  memory = 256

  restart = "unless-stopped"

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- Grafana ---

resource "docker_image" "grafana" {
  name = "grafana/grafana:10.2.0"
}

resource "docker_container" "grafana" {
  name  = "${local.project}-grafana"
  image = docker_image.grafana.image_id

  dynamic "networks_advanced" {
    for_each = [docker_network.frontend.name, docker_network.monitoring.name]
    content {
      name = networks_advanced.value
    }
  }

  env = [
    "GF_SECURITY_ADMIN_USER=${local.grafana_config.admin_user}",
    "GF_SECURITY_ADMIN_PASSWORD=${local.grafana_config.admin_password}",
    "GF_USERS_ALLOW_SIGN_UP=false",
    "GF_SERVER_ROOT_URL=http://localhost:3000",
    "GF_INSTALL_PLUGINS=grafana-clock-panel,grafana-piechart-panel",
  ]

  volumes {
    volume_name    = docker_volume.grafana_data.name
    container_path = "/var/lib/grafana"
  }

  healthcheck {
    test         = ["CMD-SHELL", "curl -f http://localhost:3000/api/health || exit 1"]
    interval     = "15s"
    timeout      = "5s"
    retries      = 3
    start_period = "30s"
  }

  memory = 256

  restart = "unless-stopped"

  depends_on = [docker_container.loki]

  dynamic "labels" {
    for_each = merge(
      local.common_labels,
      local.traefik_labels,
      {
        "traefik.http.routers.grafana.rule"                       = "PathPrefix(`/grafana`)"
        "traefik.http.routers.grafana.entrypoints"                = "web"
        "traefik.http.services.grafana.loadbalancer.server.port"  = "3000"
      }
    )
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- Cleanup Cron Job ---

resource "docker_image" "alpine" {
  name = "alpine:3.19"
}

resource "docker_container" "cleanup" {
  name  = "${local.project}-cleanup"
  image = docker_image.alpine.image_id

  command = [
    "/bin/sh", "-c",
    "while true; do echo \"[$(date)] Running cleanup...\"; find /backups -name '*.sql.gz' -mtime +${local.backup_retention_days} -delete; find /tmp-uploads -name '*.tmp' -mtime +1 -delete; echo \"[$(date)] Cleanup complete.\"; sleep 86400; done"
  ]

  networks_advanced {
    name = docker_network.backend.name
  }

  volumes {
    volume_name    = docker_volume.postgres_backups.name
    container_path = "/backups"
  }

  memory = 64

  restart = "unless-stopped"

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- Outputs ---

output "service_urls" {
  value = {
    application = "http://localhost/api"
    grafana     = "http://localhost/grafana"
    traefik_dashboard = "http://localhost:8080"
  }
}

output "replica_count" {
  value = local.api_replicas
}
