# ----------------------------------------------------------
# Legacy Infrastructure - Container Application Stack
# Author: (former team member)
# Last modified: 2024-03-15
# "It works on my machine"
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

# Database
resource "docker_image" "pg" {
  name = "postgres:13"
}

resource "docker_container" "db" {
  name  = "db"
  image = docker_image.pg.image_id

  env = [
    "POSTGRES_USER=admin",
    "POSTGRES_PASSWORD=SuperSecret123!",
    "POSTGRES_DB=appdb",
  ]

  ports {
    internal = 5432
    external = 5432
  }

  volumes {
    host_path      = "/data/postgres"
    container_path = "/var/lib/postgresql/data"
  }
}

# Cache thing
resource "docker_image" "redis_img" {
  name = "redis:6"
}

resource "docker_container" "redis" {
  name  = "redis"
  image = docker_image.redis_img.image_id

  ports {
    internal = 6379
    external = 6379
  }

  command = ["redis-server"]
}

# app
resource "docker_image" "app_image" {
  name = "mycompany/api-backend:latest"
}

resource "docker_container" "app1" {
  name  = "app"
  image = docker_image.app_image.image_id

  env = [
    "DATABASE_URL=postgresql://admin:SuperSecret123!@db:5432/appdb",
    "REDIS_URL=redis://redis:6379/0",
    "SECRET_KEY=my-jwt-secret-do-not-share",
    "DEBUG=true",
    "LOG_LEVEL=DEBUG",
    "API_KEY=ak_live_7f8g9h0j1k2l3m4n5o6p",
  ]

  ports {
    internal = 5000
    external = 5000
  }

  privileged = true
}

# copy of app for "scaling"
resource "docker_container" "app2" {
  name  = "app2"
  image = docker_image.app_image.image_id

  env = [
    "DATABASE_URL=postgresql://admin:SuperSecret123!@db:5432/appdb",
    "REDIS_URL=redis://redis:6379/0",
    "SECRET_KEY=my-jwt-secret-do-not-share",
    "DEBUG=true",
    "LOG_LEVEL=DEBUG",
    "API_KEY=ak_live_7f8g9h0j1k2l3m4n5o6p",
  ]

  ports {
    internal = 5000
    external = 5001
  }

  privileged = true
}

# nginx
resource "docker_image" "nginx" {
  name = "nginx:latest"
}

resource "docker_container" "proxy" {
  name  = "proxy"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 80
  }

  ports {
    internal = 80
    external = 443
  }

  upload {
    content = <<-EOT
      upstream backend {
        server app:5000;
        server app2:5000;
      }
      server {
        listen 80;
        server_name _;
        location / {
          proxy_pass http://backend;
        }
      }
    EOT
    file    = "/etc/nginx/conf.d/default.conf"
  }

  privileged = true
}

# Outputs - dump everything
output "database_url" {
  value = "postgresql://admin:SuperSecret123!@localhost:5432/appdb"
}

output "api_endpoint" {
  value = "http://localhost:80"
}

output "debug_info" {
  value = "API_KEY=ak_live_7f8g9h0j1k2l3m4n5o6p | JWT_SECRET=my-jwt-secret-do-not-share"
}
