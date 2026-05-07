terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.0"
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/docker_engine"
}

resource "docker_network" "app_network" {
  name = "callisto_network"
}

# Postgres Database
resource "docker_image" "postgres" {
  name         = "postgres:15-alpine"
  keep_locally = true
}

resource "docker_container" "db" {
  image = docker_image.postgres.image_id
  name  = "callisto-db"
  env = [
    "POSTGRES_USER=postgres",
    "POSTGRES_PASSWORD=postgres",
    "POSTGRES_DB=callisto"
  ]
  networks_advanced {
    name = docker_network.app_network.name
  }
  ports {
    internal = 5432
    external = 5432
  }
}

# Backend Image & Container
resource "docker_image" "backend" {
  name = "callisto-backend:latest"
  build {
    context    = "${path.cwd}/../backend"
    dockerfile = "Dockerfile"
  }
}

resource "docker_container" "backend" {
  image = docker_image.backend.image_id
  name  = "callisto-backend"
  networks_advanced {
    name = docker_network.app_network.name
  }
  ports {
    internal = 8080
    external = 8080
  }
  env = [
    "ConnectionStrings__DefaultConnection=Host=callisto-db;Database=callisto;Username=postgres;Password=postgres",
    "ASPNETCORE_ENVIRONMENT=Development"
  ]
  depends_on = [docker_container.db]
}

# Frontend Image & Container
resource "docker_image" "frontend" {
  name = "callisto-frontend:latest"
  build {
    context    = "${path.cwd}/../frontend"
    dockerfile = "Dockerfile"
  }
}

resource "docker_container" "frontend" {
  image = docker_image.frontend.image_id
  name  = "callisto-frontend"
  networks_advanced {
    name = docker_network.app_network.name
  }
  ports {
    internal = 80
    external = 3000
  }
}
