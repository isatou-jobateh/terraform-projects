variable "bucket_name" {
  type        = string
  description = "bucket name"
}

variable "environment" {
  type        = string
  description = "Name of environment"
  default     = "dev"
}

variable "project_name" {
  type        = string
  description = "Project name"
  default     = " AWS Secure Storage"
}