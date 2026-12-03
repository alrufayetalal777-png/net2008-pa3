terraform {
  required_version = ">= 1.4.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
  }
}

provider "docker" {}

# run.sh builds this image locally before apply.
data "docker_image" "app" {
  name = "net2008-pa3:1.0"
}

resource "docker_image" "debian" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

resource "docker_network" "report" {
  name = "pa3-net"
}

resource "docker_volume" "output" {
  name = "pa3-out"
}

# A changed log must run the one-shot app again, even at the same file path.
resource "terraform_data" "input_log" {
  triggers_replace = filesha256("${path.module}/../data/access.log")
}

resource "docker_container" "app" {
  name     = "pa3-app"
  image    = data.docker_image.app.id
  command  = ["/data/access.log", "/out"]
  must_run = false
  attach   = true

  networks_advanced {
    name = docker_network.report.name
  }
  labels {
    label = "owner"
    value = var.student_id_last4
  }
  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }
  volumes {
    volume_name    = docker_volume.output.name
    container_path = "/out"
  }

  lifecycle {
    replace_triggered_by = [terraform_data.input_log]
    postcondition {
      condition     = self.exit_code == 0
      error_message = "The log summary program did not exit successfully."
    }
  }
}

resource "docker_container" "report" {
  name    = "pa3-report"
  image   = docker_image.debian.image_id
  command = ["sleep", "infinity"]

  # The app initializes the volume with its non-root owner and writes both reports.
  depends_on = [docker_container.app]

  networks_advanced {
    name = docker_network.report.name
  }
  labels {
    label = "owner"
    value = var.student_id_last4
  }
  volumes {
    volume_name    = docker_volume.output.name
    container_path = "/out"
    read_only      = true
  }
  ports {
    internal = 80
    external = var.report_port
    ip       = "127.0.0.1"
  }
}
