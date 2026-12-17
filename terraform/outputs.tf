output "app_url" {
  description = "Localhost URL of the Terraform-provisioned TaskFlow frontend"
  value       = "http://localhost:${var.app_port}"
}

output "network_name" {
  description = "Docker bridge network provisioned by Terraform"
  value       = docker_network.tf_net.name
}
