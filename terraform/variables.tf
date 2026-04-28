variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used on all resource names and tags"
  type        = string
  default     = "obs-lab"
}

variable "your_ip_cidr" {
  description = "Your public IP in CIDR notation (e.g. 1.2.3.4/32) — used to restrict SSH and HTTP ingress"
  type        = string
}

variable "key_pair_name" {
  description = "EC2 key pair for SSH. Leave null to use SSM Session Manager instead (recommended)"
  type        = string
  default     = null
}

variable "db_password" {
  description = "Master password for the RDS MySQL instance"
  type        = string
  sensitive   = true
}
