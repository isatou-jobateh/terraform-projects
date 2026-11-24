terraform {
  required_providers {
    local = {
        source = "hashicorp/local"
        version = "~> 2.5"
    }
  }
}

module "project-message" {
  source = "./modules/project-message"
  project_owner = var.project_owner
  environment = var.environment
}

locals {
  project_name = upper(var.project_name)
  content = format("Project: %s, Owner: %s, Environment: %s", local.project_name, var.project_owner, var.environment)
  value = format("Owner: %s, Environment: %s", var.project_owner, var.environment)
}

resource "local_file" "main_file" {
  filename = "project_info.txt"
  content = local.content
}

resource "local_file" "summary_file" {
  count = var.create_file ? 1 : 0 
  filename = "project_summary.txt"
  content = local.value
}