output "welcome_message" {
  value = module.project-message.read_welcome_message
}

output "main_project_filename" {
  value = local_file.main_file.filename 
}

output "summary_file_status" {
  value = var.create_file ? "Enabled" : "Disabled"
}

output "project_name" {
  value = local.project_name
}

output "project_summary_file" {
  value = one(local_file.summary_file[*].filename)
}