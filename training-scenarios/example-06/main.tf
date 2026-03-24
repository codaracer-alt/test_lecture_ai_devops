terraform {
  required_version = ">= 1.5.0"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

locals {
  env    = terraform.workspace
  prefix = "myproject-${local.env}"
  common_labels = {
    "managed-by" = "terraform"
    "project"    = "myproject"
    "env"        = local.env
  }
}

# ---------- Networks ----------

resource "docker_network" "frontend" {
  name   = "${local.prefix}-frontend"
  driver = "bridge"
  ipam_config {
    subnet  = "172.20.0.0/24"
    gateway = "172.20.0.1"
  }
}

resource "docker_network" "backend" {
  name   = "${local.prefix}-backend"
  driver = "bridge"
  internal = true
}

# ---------- Volumes ----------

resource "docker_volume" "db_data" {
  name = "${local.prefix}-db-data"
  lifecycle {
    prevent_destroy = true
  }
}

resource "docker_volume" "redis_data" {
  name = "${local.prefix}-redis-data"
}

# ---------- Images ----------

resource "docker_image" "nginx" {
  name         = "nginx:1.25-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name         = "node:20-alpine"
  keep_locally = true
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

# ---------- Database ----------

resource "docker_container" "postgres" {
  name  = "${local.prefix}-db"
  image = docker_image.postgres.image_id

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
    "PGDATA=/var/lib/postgresql/data/pgdata"
  ]

  networks_advanced {
    name = docker_network.backend.id
  }

  volumes {
    volume_name    = docker_volume.db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  memory = 512

  healthcheck {
    test         = ["CMD-SHELL", "pg_isready -U ${var.db_user}"]
    interval     = "10s"
    timeout      = "5s"
    retries      = 5
    start_period = "30s"
  }

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }

  restart = "unless-stopped"
  
  provisioner "local-exec" {
    command = "echo 'Database container ${self.name} started with ID ${self.id}'"
  }
}

# ---------- Redis Cache ----------

resource "docker_container" "redis" {
  name  = "${local.prefix}-redis"
  image = docker_image.redis.image_id

  command = [
    "redis-server",
    "--appendonly", "yes",
    "--maxmemory", "128mb",
    "--maxmemory-policy", "allkeys-lru",
    "--requirepass", "${var.redis_password}"
  ]

  networks_advanced {
    name = docker_network.backend.id
  }

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }

  memory = 256

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }

  restart = "unless-stopped"
}

# ---------- Application ----------

resource "docker_container" "app" {
  count = var.app_replicas
  name  = "${local.prefix}-app-${count.index}"
  image = docker_image.app.image_id

  env = [
    "NODE_ENV=${local.env}",
    "DB_HOST=${docker_container.postgres.name}",
    "DB_PORT=5432",
    "DB_NAME=${var.db_name}",
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${var.db_password}",
    "REDIS_URL=redis://:${var.redis_password}@${docker_container.redis.name}:6379",
    "PORT=3000",
    "LOG_LEVEL=${var.log_level}",
    "JWT_SECRET=${var.jwt_secret}"
  ]

  networks_advanced {
    name = docker_network.frontend.id
  }

  networks_advanced {
    name = docker_network.backend.id
  }

  ports {
    internal = 3000
    external = 3000 + count.index
  }

  memory     = 512
  cpu_shares = 512

  healthcheck {
    test         = ["CMD", "wget", "--spider", "-q", "http://localhost:3000/health"]
    interval     = "15s"
    timeout      = "5s"
    retries      = 3
    start_period = "20s"
  }

  dynamic "labels" {
    for_each = merge(local.common_labels, {
      "service"  = "app"
      "instance" = tostring(count.index)
    })
    content {
      label = labels.key
      value = labels.value
    }
  }

  restart = "unless-stopped"

  depends_on = [
    docker_container.postgres,
    docker_container.redis
  ]
}

# ---------- Nginx Reverse Proxy ----------

resource "docker_container" "nginx" {
  name  = "${local.prefix}-nginx"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.frontend.id
  }

  ports {
    internal = 80
    external = var.nginx_port
  }

  ports {
    internal = 443
    external = var.nginx_ssl_port
  }

  upload {
    content = templatefile("${path.module}/templates/nginx.conf.tpl", {
      app_servers = [for i in range(var.app_replicas) : {
        name = "${local.prefix}-app-${i}"
        port = 3000
      }]
      server_name = var.domain_name
    })
    file = "/etc/nginx/nginx.conf"
  }

  memory = 128

  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }

  restart = "unless-stopped"

  depends_on = [docker_container.app]
}

# ---------- Variables ----------

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_user" {
  type    = string
  default = "appuser"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "redis_password" {
  type      = string
  sensitive = true
}

variable "jwt_secret" {
  type      = string
  sensitive = true
}

variable "app_replicas" {
  type    = number
  default = 2
}

variable "log_level" {
  type    = string
  default = "info"
}

variable "nginx_port" {
  type    = number
  default = 8080
}

variable "nginx_ssl_port" {
  type    = number
  default = 8443
}

variable "domain_name" {
  type    = string
  default = "app.local"
}

# ---------- Outputs ----------

output "nginx_url" {
  value = "http://localhost:${var.nginx_port}"
}

output "app_container_ids" {
  value = docker_container.app[*].id
}

output "db_container_id" {
  value     = docker_container.postgres.id
  sensitive = false
}
