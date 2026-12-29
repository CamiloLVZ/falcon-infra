variable "aws_region" {
  description = "AWS region where the Falcon Booking infrastructure lives"
  type        = string
  default     = "us-east-2"
}

variable "environment" {
  description = "Deployment Environment (prod, staging, dev)"
  type        = string
  default     = "prod"
}

variable "api_domain" {
  description = "API subdomain managed in Route 53"
  type        = string
  default     = "api.falconbooking.org"
}

variable "ec2_public_ip" {
  description = "Current public IPv4 address of the EC2 running Caddy and Spring Boot"
  type        = string
  default     = "52.15.148.174"
}