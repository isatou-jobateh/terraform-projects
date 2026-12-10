variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR Block"
  default     = "10.0.0.0/16"

}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public Subnet CIDR"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private Subnet CIDR"
  default     = ["10.0.11.0/24", "10.0.12.0/24"]

}

variable "availability_zones" {
  type        = list(string)
  description = "Name of Availability Zones"
  default     = ["eu-west-1a", "eu-west-1b"]
}

variable "project_name" {
  type        = string
  description = "Project name"
  default     = "aws networking vpc"
}

variable "environment" {
  type        = string
  description = "Name of project environment"
  default     = "dev"

}