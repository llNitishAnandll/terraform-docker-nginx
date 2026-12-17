terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"            # check the Registry page for the latest 3.x
    }
  }
}

provider "docker" {}

resource "docker_image" "nginx" {
  name = var.nginx_image         # nginx image with a pinned version, like you did before
}

resource "docker_container" "nginx" {
  name  = var.nginx_container_name       # any name for the container
  image = docker_image.nginx.image_id
  restart = "unless-stopped"

  ports {
    internal = var.internal_port                # port Nginx listens on inside the container
    external = var.external_port              # port on your machine
  }
}