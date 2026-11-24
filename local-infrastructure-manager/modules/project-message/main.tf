resource "local_file" "welcome_message" {
filename = "Welcome_message.txt"
 content = "Welcome ${var.project_owner }, to the ${var.environment} environment."
}