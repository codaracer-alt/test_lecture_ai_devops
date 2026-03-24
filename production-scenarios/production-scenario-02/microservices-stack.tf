# ----------------------------------------------------------
# Microservices Stack - Docker Infrastructure
# Team: Platform Engineering
# Status: "Ready for review"
# ----------------------------------------------------------

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# --- Network ---

resource "docker_network" "microservices" {
  name   = "ms-network"
  driver = "bridge"
}

# --- PostgreSQL Primary ---

resource "docker_image" "postgres" {
  name = "postgres:15-alpine"
}

resource "docker_container" "db_primary" {
  name  = "postgres-primary"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.microservices.name
  }

  env = [
    "POSTGRES_USER=app_user",
    "POSTGRES_PASSWORD=changeme123",
    "POSTGRES_DB=orders",
  ]

  memory = 64

  ports {
    internal = 5432
    external = 5432
  }

  volumes {
    host_path      = "/data/postgres"
    container_path = "/var/lib/postgresql/data"
  }

  restart = "unless-stopped"
}

# --- PostgreSQL Read Replica ---

resource "docker_container" "db_replica" {
  name  = "postgres-replica"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.microservices.name
  }

  env = [
    "POSTGRES_USER=app_user",
    "POSTGRES_PASSWORD=changeme123",
    "POSTGRES_DB=orders",
    "PGMASTER=postgres-replica",
  ]

  memory = 64

  volumes {
    host_path      = "/data/postgres"
    container_path = "/var/lib/postgresql/data"
  }

  restart = "unless-stopped"
}

# --- RabbitMQ ---

resource "docker_image" "rabbitmq" {
  name = "rabbitmq:3-management"
}

resource "docker_container" "queue" {
  name  = "rabbitmq"
  image = docker_image.rabbitmq.image_id

  networks_advanced {
    name = docker_network.microservices.name
  }

  ports {
    internal = 5672
    external = 5672
  }

  ports {
    internal = 15672
    external = 15672
  }

  restart = "unless-stopped"
}

# --- Order Service ---

resource "docker_image" "order_service" {
  name = "mycompany/order-service:2.1.0"
}

resource "docker_container" "order_service" {
  name  = "order-service"
  image = docker_image.order_service.image_id

  networks_advanced {
    name = docker_network.microservices.name
  }

  env = [
    "DB_HOST=postgres-primary",
    "DB_PORT=5432",
    "DB_USER=app_user",
    "DB_PASS=changeme123",
    "DB_NAME=orders",
    "QUEUE_HOST=rabbitmq",
    "QUEUE_NAME=order-events",
  ]

  ports {
    internal = 8080
    external = 8080
  }

  healthcheck {
    test         = ["CMD", "curl", "-f", "http://localhost:3000/health"]
    interval     = "30s"
    timeout      = "5s"
    retries      = 3
    start_period = "10s"
  }

  restart = "no"

  memory = 256
}

# --- Notification Service ---

resource "docker_image" "notification_service" {
  name = "mycompany/notification-service:1.4.0"
}

resource "docker_container" "notification_service" {
  name  = "notification-service"
  image = docker_image.notification_service.image_id

  env = [
    "QUEUE_HOST=rabbitmq",
    "QUEUE_NAME=notifications",
    "SMTP_HOST=smtp.company.internal",
    "SMTP_USER=noreply@company.com",
    "SMTP_PASS=email_pass_456",
    "DB_HOST=postgres-primary",
    "DB_PORT=5432",
    "DB_USER=app_user",
    "DB_PASS=changeme123",
    "DB_NAME=orders",
  ]

  ports {
    internal = 8081
    external = 8081
  }

  healthcheck {
    test         = ["CMD", "curl", "-f", "http://localhost:8081/health"]
    interval     = "30s"
    timeout      = "5s"
    retries      = 3
    start_period = "15s"
  }

  restart = "unless-stopped"

  memory = 256
}

# --- Outputs ---

output "order_service_url" {
  value = "http://localhost:8080"
}

output "rabbitmq_management" {
  value = "http://localhost:15672 (guest/guest)"
}

output "database_connection" {
  value = "postgresql://app_user:changeme123@localhost:5432/orders"
}
