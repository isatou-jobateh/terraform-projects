## AWS Monitoring and Alerting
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

resource "aws_sns_topic" "sns_topic" {
  name = "${var.project_name}-${var.environment}-alerts"
  tags = local.common_tags
}

resource "aws_sns_topic_subscription" "aws_sns" {
  topic_arn = aws_sns_topic.sns_topic.arn
  protocol  = "email"
  endpoint  = var.alert_email_address
}

resource "aws_cloudwatch_metric_alarm" "cloudwatch_alarm" {
  alarm_name          = "${var.project_name}-${var.environment}-cpu-alarm"
  alarm_description   = "Triggers when EC2 CPU utilization exceeds ${var.cpu_threshold}% for 10 minutes"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = var.cpu_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"
  dimensions = {
    InstanceId = var.instance_id
  }
  alarm_actions = [aws_sns_topic.sns_topic.arn]
  tags          = local.common_tags
}

resource "aws_cloudwatch_dashboard" "cloudwatch_dashboard" {
  dashboard_name = "${var.project_name}-${var.environment}-dashboard"
  dashboard_body = jsonencode({
    "widgets" : [
      {
        "type" : "metric",
        "x" : 0,
        "y" : 0,
        "width" : 12,
        "height" : 6,

        "properties" : {
          "metrics" : [
            ["AWS/EC2", "CPUUtilization", "InstanceId", var.instance_id]

          ]
          "period" : 300,
          "stat" : "Average",
          "region" : var.aws_region,
          "title" : "EC2 CPU Utilization"
        }

      }
    ]
  })
}

locals {
  common_tags = {
    "Project"     = upper(var.project_name)
    "Environment" = var.environment
    "ManagedBy"   = "Terraform"
  }
}

