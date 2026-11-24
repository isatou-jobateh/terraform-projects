variable "project_owner" {
  type = string
  default = "Aisha"
}

variable "environment" {
  type = string
  default = "dev"
}

variable "create_file" {
  type = bool
  description = "create file"
  default = false
}

variable "project_name" {
  type = string
   default = "local infrastructure manager"
}