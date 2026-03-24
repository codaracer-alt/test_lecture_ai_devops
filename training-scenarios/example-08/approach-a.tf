# Approach A: Flat structure - all resources in one file
# Uses count for multiple containers, simpler but less flexible

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

variable "environment" {
  type    = string
  default = "dev"
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "db_password" {
  type      = string
  sensitive = true
  default   = "changeme"
}

# --- Network ---
resource "docker_network" "app_net" {
  name = "${var.environment}-app-network"
}

# --- Database ---
resource "docker_image" "postgres" {
  name = "postgres:16-alpine"
}

resource "docker_volume" "pg_data" {
  name = "${var.environment}-pgdata"
}

resource "docker_container" "db" {
  name  = "${var.environment}-postgres"
  image = docker_image.postgres.image_id
  
  env = [
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=appdb"
  ]
  
  volumes {
    volume_name    = docker_volume.pg_data.name
    container_path = "/var/lib/postgresql/data"
  }
  
  networks_advanced {
    name = docker_network.app_net.id
  }
}

# --- Application (3 instances) ---
resource "docker_image" "app" {
  name = "nginx:alpine"
}

resource "docker_container" "app" {
  count = 3
  name  = "${var.environment}-app-${count.index}"
  image = docker_image.app.image_id
  
  ports {
    internal = 80
    external = var.app_port + count.index
  }
  
  env = [
    "DB_HOST=${docker_container.db.name}",
    "DB_PASSWORD=${var.db_password}",
    "INSTANCE_ID=${count.index}"
  ]
  
  networks_advanced {
    name = docker_network.app_net.id
  }
  
  depends_on = [docker_container.db]
}

# --- Outputs ---
output "app_urls" {
  value = [for i in range(3) : "http://localhost:${var.app_port + i}"]
}

output "db_name" {
  value = docker_container.db.name
}
