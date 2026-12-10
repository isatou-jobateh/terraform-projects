output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.instance.id
}

output "public_ip" {
  description = "The public IP address assigned to the EC2 instance"
  value       = aws_instance.instance.public_ip
}