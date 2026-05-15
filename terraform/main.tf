# main.tf — NoteFlow Infrastructure as Code
# Uses local-exec and null_resource to simulate deployment
# No cloud account required.

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# ──────────────────────────────────────────────
# VARIABLES
# ──────────────────────────────────────────────
variable "app_name" {
  description = "Name of the application"
  type        = string
  default     = "noteflow-app"
}

variable "app_port" {
  description = "Host port to expose the app on"
  type        = number
  default     = 8080
}

variable "image_tag" {
  description = "Docker image tag to deploy"
  type        = string
  default     = "latest"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "local"

  validation {
    condition     = contains(["local", "staging", "production"], var.environment)
    error_message = "Environment must be one of: local, staging, production."
  }
}

# ──────────────────────────────────────────────
# LOCAL VALUES
# ──────────────────────────────────────────────
locals {
  container_name = "${var.app_name}-${var.environment}"
  image_name     = "${var.app_name}:${var.image_tag}"
  deploy_dir     = "${path.module}/deploy"
  config_file    = "${local.deploy_dir}/app-config.json"
}

# ──────────────────────────────────────────────
# RESOURCE: Deployment directory
# ──────────────────────────────────────────────
resource "null_resource" "create_deploy_dir" {
  provisioner "local-exec" {
    command = "mkdir -p ${local.deploy_dir}"
  }
}

# ──────────────────────────────────────────────
# RESOURCE: App config file (simulates config mgmt)
# ──────────────────────────────────────────────
resource "local_file" "app_config" {
  depends_on = [null_resource.create_deploy_dir]

  filename = local.config_file
  content  = jsonencode({
    app_name    = var.app_name
    environment = var.environment
    port        = var.app_port
    image       = local.image_name
    container   = local.container_name
    deployed_at = timestamp()
  })
}

# ──────────────────────────────────────────────
# RESOURCE: Build Docker image
# ──────────────────────────────────────────────
resource "null_resource" "docker_build" {
  triggers = {
    # Rebuild if any source file changes
    app_hash = filemd5("${path.module}/../app/index.html")
  }

  provisioner "local-exec" {
    command     = "docker build -t ${local.image_name} ${path.module}/.."
    working_dir = path.module
  }
}

# ──────────────────────────────────────────────
# RESOURCE: Stop existing container (if any)
# ──────────────────────────────────────────────
resource "null_resource" "stop_existing" {
  depends_on = [null_resource.docker_build]

  provisioner "local-exec" {
    command = "docker stop ${local.container_name} 2>/dev/null || true && docker rm ${local.container_name} 2>/dev/null || true"
  }
}

# ──────────────────────────────────────────────
# RESOURCE: Run Docker container
# ──────────────────────────────────────────────
resource "null_resource" "docker_run" {
  depends_on = [null_resource.stop_existing]

  provisioner "local-exec" {
    command = <<-EOT
      docker run -d \
        --name ${local.container_name} \
        -p ${var.app_port}:80 \
        --restart unless-stopped \
        -l environment=${var.environment} \
        -l app=${var.app_name} \
        ${local.image_name}
      echo "Container ${local.container_name} started on port ${var.app_port}"
    EOT
  }

  provisioner "local-exec" {
    when    = destroy
    command = "docker stop noteflow-app-local 2>/dev/null || true && docker rm noteflow-app-local 2>/dev/null || true"
  }
}

# ──────────────────────────────────────────────
# OUTPUTS
# ──────────────────────────────────────────────
output "app_url" {
  value       = "http://localhost:${var.app_port}"
  description = "URL to access the running application"
}

output "container_name" {
  value       = local.container_name
  description = "Docker container name"
}

output "image_name" {
  value       = local.image_name
  description = "Docker image used"
}

output "config_file_path" {
  value       = local.config_file
  description = "Path to the generated app config file"
}
