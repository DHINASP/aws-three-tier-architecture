variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "three-tier"
}

variable "vpc_cidr" {
  description = "VPC CIDR range"
  type        = string
  default     = "10.0.0.0/16"
}

variable "enable_nat_gateway" {
  description = "Enable paid NAT Gateways"
  type        = bool
  default     = false
}
variable "enable_rds" {
  description = "Enable paid RDS database deployment"
  type        = bool
  default     = false
}