# Approach B: Module-based structure with for_each
# More complex but more flexible and reusable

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

variable "db_password" {
  type      = string
  sensitive = true
  default   = "changeme"
}

variable "services" {
  type = map(object({
    image         = string
    internal_port = number
    external_port = number
    env_vars      = map(string)
    memory        = optional(number, 256)
    cpu_shares    = optional(number, 512)
    volumes       = optional(map(string), {})
    depends_on_db = optional(bool, false)
    replicas      = optional(number, 1)
  }))
  default = {
    "web-frontend" = {
      image         = "nginx:alpine"
      internal_port = 80
      external_port = 8080
      env_vars      = { "NGINX_WORKER_PROCESSES" = "auto" }
      memory        = 128
      depends_on_db = false
    }
    "api-backend" = {
      image         = "nginx:alpine"
      internal_port = 80
      external_port = 8081
      env_vars      = { "LOG_LEVEL" = "info" }
      memory        = 512
      depends_on_db = true
      replicas      = 2
    }
    "worker" = {
      image         = "nginx:alpine"
      internal_port = 80
      external_port = 8082
      env_vars      = { "WORKER_CONCURRENCY" = "4" }
      memory        = 256
      depends_on_db = true
    }
  }
}

locals {
  common_labels = {
    "managed-by"  = "terraform"
    "environment" = var.environment
  }
  
  # Flatten replicas into individual service instances
  service_instances = merge([
    for name, svc in var.services : {
      for i in range(svc.replicas) :
      "${name}-${i}" => merge(svc, { service_name = name, instance = i })
    }
  ]...)
}

# --- Network ---
resource "docker_network" "main" {
  name = "${var.environment}-main-network"
  
  labels {
    label = "managed-by"
    value = "terraform"
  }
}

# --- Images ---
resource "docker_image" "services" {
  for_each = toset([for s in var.services : s.image])
  name     = each.value
}

resource "docker_image" "postgres" {
  name = "postgres:16-alpine"
}

# --- Database ---
resource "docker_volume" "pg_data" {
  name = "${var.environment}-pgdata"
  
  labels {
    label = "managed-by"
    value = "terraform"
  }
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
    name = docker_network.main.id
  }
  
  memory = 512
  
  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U postgres"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }
  
  dynamic "labels" {
    for_each = local.common_labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# --- Service Containers ---
resource "docker_container" "services" {
  for_each = local.service_instances
  
  name  = "${var.environment}-${each.key}"
  image = docker_image.services[each.value.image].image_id
  
  ports {
    internal = each.value.internal_port
    external = each.value.external_port + each.value.instance
  }
  
  env = concat(
    [for k, v in each.value.env_vars : "${k}=${v}"],
    each.value.depends_on_db ? [
      "DB_HOST=${docker_container.db.name}",
      "DB_PASSWORD=${var.db_password}",
    ] : [],
    ["INSTANCE_ID=${each.value.instance}"]
  )
  
  networks_advanced {
    name = docker_network.main.id
  }
  
  memory     = each.value.memory
  cpu_shares = each.value.cpu_shares
  
  dynamic "labels" {
    for_each = merge(local.common_labels, {
      "service"  = each.value.service_name
      "instance" = tostring(each.value.instance)
    })
    content {
      label = labels.key
      value = labels.value
    }
  }
  
  depends_on = each.value.depends_on_db ? [docker_container.db] : []
}

# --- Outputs ---
output "service_urls" {
  value = {
    for name, inst in local.service_instances :
    name => "http://localhost:${inst.external_port + inst.instance}"
  }
}

output "db_name" {
  value = docker_container.db.name
}

output "service_count" {
  value = length(local.service_instances)
}
