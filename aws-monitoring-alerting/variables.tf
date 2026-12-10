variable "aws_region" {
  type        = string
  description = "AWS Region"
  default     = "eu-west-1"
}

variable "instance_id" {
  type        = string
  description = "The ID of the EC2 instance to monitor"
  default     = "i-046784f59cbfafe1f0"
}

variable "alert_email_address" {
  type        = string
  description = "Email address that receives cloudwatch alarm notifications via SNS"
  default     = "alert@example.com"
}

variable "cpu_threshold" {
  type        = string
  description = "CPU utilization percentage threshold that triggers the cloudwatch alarm"
  default     = "80"

}

variable "project_name" {
  type        = string
  description = "Project Name"
  default     = "aws-infrastructure-project"
}

variable "environment" {
  type        = string
  description = "Project Environment"
  default     = "dev"
}