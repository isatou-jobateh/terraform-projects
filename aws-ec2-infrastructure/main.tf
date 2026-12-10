terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region                      = var.aws_region
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]
  count       = var.ami_lookup ? 1 : 0

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

locals {
  ami_id = var.ami_lookup ? data.aws_ami.amazon_linux_2023[0].id : var.ami_placeholder
}

resource "aws_security_group" "aws_security" {
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "ingress_rule" {
  security_group_id = aws_security_group.aws_security.id
  cidr_ipv4         = var.ssh_ip
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "http_ingress_rule" {
  security_group_id = aws_security_group.aws_security.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.aws_security.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"

}

resource "aws_instance" "instance" {
  ami                     = local.ami_id
  instance_type           = var.instance_type
  subnet_id               = var.subnet_id
  vpc_security_group_ids  = [aws_security_group.aws_security.id]
  disable_api_termination = true
  root_block_device {
    encrypted = true
  }
  tags = merge(
    local.common_tags, {
      Name = "${var.project_name}-ec2"
    }
  )
}

locals {
  common_tags = {
    "Project"     = upper(var.project_name)
    "Environment" = var.environment
    "ManagedBy"   = "Terraform"
  }
}