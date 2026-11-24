output "bucket_name" {
  description = "Name of S3 bucket"
  value       = aws_s3_bucket.aws_bucket.bucket
}

output "resource_info" {
  value = local.tags_map
}

output "bucket_arn" {
  description = "Amazon Resource Name"
  value       = aws_s3_bucket.aws_bucket.arn
}

output "bucket_id" {
  description = "S3 bucket ID"
  value       = aws_s3_bucket.aws_bucket.id
}