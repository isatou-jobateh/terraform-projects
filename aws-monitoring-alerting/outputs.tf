output "alarm_name" {
  description = "Alarm Name"
  value       = aws_cloudwatch_metric_alarm.cloudwatch_alarm.alarm_name
}

output "sns_topic_arn" {
  description = "SNS Topic ARN"
  value       = aws_sns_topic.sns_topic.arn
}

output "dashboard_name" {
  description = "Alarm Dashboard Name"
  value       = aws_cloudwatch_dashboard.cloudwatch_dashboard.dashboard_name
}