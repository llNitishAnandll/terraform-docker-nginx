variable "nginx_image" {
  description = "The Docker image for Nginx"
  default     = "nginx:1.31.11-alpine-slim"
  type        = string
}

variable "nginx_container_name" {
  description = "The name of the Nginx container"
  default     = "nginx-container"
  type        = string
}

variable "external_port" {
  description = "The external port for the Nginx container"
  default     = 8080
  type        = number
}

variable "internal_port" {
  description = "The internal port for the Nginx container"
  default     = 80
  type        = number
}