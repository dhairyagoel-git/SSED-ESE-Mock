variable "app_port" {
  description = "Host port mapped to the Terraform-managed TaskFlow frontend"
  type        = number
  default     = 8082
}

variable "environment" {
  description = "Deployment environment label"
  type        = string
  default     = "lab3-local"
}
