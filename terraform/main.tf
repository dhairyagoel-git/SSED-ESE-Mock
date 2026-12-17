resource "docker_network" "tf_net" {
  name   = "taskflow-tf-net"
  driver = "bridge"

  labels {
    label = "project"
    value = "taskflow"
  }

  labels {
    label = "env"
    value = var.environment
  }
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

resource "docker_image" "backend" {
  name         = "localhost:5000/ssed-backend:1.0.0"
  keep_locally = true
}

resource "docker_image" "frontend" {
  name         = "localhost:5000/ssed-frontend:1.0.0"
  keep_locally = true
}

resource "docker_container" "postgres" {
  name    = "tf-taskflow-postgres"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=taskflow",
    "POSTGRES_USER=taskflow_user",
    "POSTGRES_PASSWORD=taskflow_local_db_pass",
  ]

  mounts {
    target    = "/docker-entrypoint-initdb.d/init.sql"
    source    = abspath("${path.module}/../backend/db/init.sql")
    type      = "bind"
    read_only = true
  }

  networks_advanced {
    name    = docker_network.tf_net.name
    aliases = ["postgres"]
  }

  labels {
    label = "project"
    value = "taskflow"
  }

  labels {
    label = "env"
    value = var.environment
  }
}

resource "docker_container" "redis" {
  name    = "tf-taskflow-redis"
  image   = docker_image.redis.image_id
  restart = "unless-stopped"

  networks_advanced {
    name    = docker_network.tf_net.name
    aliases = ["redis"]
  }

  labels {
    label = "project"
    value = "taskflow"
  }

  labels {
    label = "env"
    value = var.environment
  }
}

resource "docker_container" "backend" {
  name    = "tf-taskflow-backend"
  image   = docker_image.backend.image_id
  restart = "unless-stopped"

  depends_on = [
    docker_container.postgres,
    docker_container.redis,
  ]

  env = [
    "PORT=3000",
    "DATABASE_URL=postgresql://taskflow_user:taskflow_local_db_pass@postgres:5432/taskflow",
    "REDIS_URL=redis://redis:6379",
    "JWT_SECRET=taskflow_terraform_local_dev_jwt_token",
  ]

  networks_advanced {
    name    = docker_network.tf_net.name
    aliases = ["backend"]
  }

  labels {
    label = "project"
    value = "taskflow"
  }

  labels {
    label = "env"
    value = var.environment
  }
}

resource "docker_container" "frontend" {
  name    = "tf-taskflow-frontend"
  image   = docker_image.frontend.image_id
  restart = "unless-stopped"

  depends_on = [
    docker_container.backend,
  ]

  ports {
    internal = 80
    external = var.app_port
  }

  networks_advanced {
    name    = docker_network.tf_net.name
    aliases = ["frontend"]
  }

  labels {
    label = "project"
    value = "taskflow"
  }

  labels {
    label = "env"
    value = var.environment
  }
}
