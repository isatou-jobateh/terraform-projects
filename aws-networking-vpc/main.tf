terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region                      = "eu-west-1"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

resource "aws_vpc" "networking_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = local.common_tags
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.networking_vpc.id
  count                   = length(var.public_subnet_cidrs)
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true
  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}--public-${count.index + 1}"
    }
  )
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.networking_vpc.id
  count             = length(var.private_subnet_cidrs)
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}--private-${count.index + 1}"
    }
  )
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.networking_vpc.id
  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}--gateway"
    }
  )
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.networking_vpc.id

  route {
    cidr_block = "0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}--public-rt"
    }
  )
}
resource "aws_route_table_association" "public_accoc" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public_subnet[count.index].id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.networking_vpc.id
  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}--private-rt-"
    }
  )
}

resource "aws_route_table_association" "private_accoc" {
  count          = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private_subnet[count.index].id
  route_table_id = aws_route_table.private_route_table.id

}

locals {
  common_tags = {
    "Project"     = upper(var.project_name)
    "Environment" = var.environment
    "ManagedBy" : "Terraform"
  }
}