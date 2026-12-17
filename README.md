# terraform-docker-nginx

Runs an Nginx container using Terraform and the Docker provider, instead of `docker run`.

My first Terraform project. It covers the core workflow (`init`, `plan`, `apply`, `destroy`), resource references and input variables.

## What it builds

| Resource | Purpose |
|---|---|
| `docker_image.nginx` | Pulls a pinned Nginx image |
| `docker_container.nginx` | Runs it with a port mapping and a restart policy |

The container uses `image = docker_image.nginx.image_id`. That reference tells Terraform the container depends on the image, so it pulls the image first on `apply` and removes the container first on `destroy`.

## Files

| File | Purpose |
|---|---|
| `main.tf` | Provider, image and container |
| `variables.tf` | Input variables with types, descriptions and defaults |

Terraform reads every `.tf` file in the folder as one configuration. The split into files is just for readability.

## Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| `nginx_image` | string | `nginx:1.31.11-alpine-slim` | Image and tag to run |
| `nginx_container_name` | string | `nginx-container` | Container name |
| `external_port` | number | `8080` | Port on the host |
| `internal_port` | number | `80` | Port Nginx listens on inside the container. Must stay `80` for the official image |

## Run it

```bash
terraform init      # download the Docker provider and create the lock file
terraform plan      # preview the changes without making them
terraform apply     # create the image and container
curl localhost:8080 # Nginx welcome page
terraform destroy   # remove everything Terraform created
```

## Overriding variables

Values are taken from the default, then `terraform.tfvars`, then `TF_VAR_` environment variables, then `-var` on the command line. Later sources win.

```bash
terraform apply -var="external_port=9090"
curl localhost:9090
```

`-var` isn't remembered, so the next plain `apply` goes back to the default. For a permanent change, put it in `terraform.tfvars`:

```hcl
external_port = 9090
```

## Reading a plan

| Symbol | Meaning |
|---|---|
| `+` | Create |
| `-` | Destroy |
| `~` | Update in place |
| `-/+` | Replace (destroy, then create) |

Changing `external_port` produced this:

```
-/+ resource "docker_container" "nginx"
    ~ external = 8080 -> 9090 # forces replacement
Plan: 1 to add, 0 to change, 1 to destroy.
```

Docker can't change the port mapping of a running container, so Terraform has to replace it. The image wasn't touched, because nothing about it changed. On real infrastructure, `-/+` can mean downtime or data loss, so it's the line to check before typing `yes`.

## What I learned

- `init` downloads provider plugins and creates `.terraform.lock.hcl`, which pins their versions.
- `plan` compares the code with what exists now and shows what would change, without touching anything.
- Resources reference each other (`docker_image.nginx.image_id`), and Terraform uses those references to decide the order.
- Terraform only manages what it created. Other containers and images are left alone.
- Text values need quotes. Numbers and references don't.
- Variables are declared with `variable "name" { }` and used with `var.name`.
- Only make something a variable if people should be able to change it. A value that must stay fixed, like the port the app listens on, is safer hardcoded.
- `-auto-approve` skips the review step. Fine in a lab, risky on real infrastructure.
