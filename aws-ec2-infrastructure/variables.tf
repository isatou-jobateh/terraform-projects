variable "aws_region" {
  type        = string
  description = "AWS Region"
  default     = "eu-west-1"
}
variable "instance_type" {
  type        = string
  description = "The instance type"
  default     = "t3.micro"
}
variable "ssh_ip" {
  type        = string
  description = "SSH source IP CIDR"
}

variable "vpc_id" {
  type        = string
  description = "Existing VPC ID where resources will be created"
  default     = "vpc-0abc123defe567890"
}

variable "ami_lookup" {
  type        = bool
  description = "Look up the latest Amazon Linux AMI"
  default     = true
}

variable "ami_placeholder" {
  type        = string
  description = "Fallback placeholder AMI ID when AMI lookup  is disabled"
  default     = "ami-046784f59cbfafe1f0"
}

variable "subnet_id" {
  type        = string
  description = "Existing Subnet ID for the EC2 instance"
  default     = "subnet-0abc123def4567890"
}
variable "project_name" {
  type        = string
  description = "Project name"
  default     = "aws-ec2-infrastructure"
}
variable "environment" {
  type        = string
  description = "Project Environment"
  default     = "dev"
}