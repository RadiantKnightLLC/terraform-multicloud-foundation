variable "name" {
  description = "Name prefix for VPC resources"
  type        = string
}

variable "region" {
  description = "GCP region for the VPC"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block for the primary subnetwork"
  type        = string
  default     = "10.0.0.0/24"
}

variable "pods_cidr" {
  description = "CIDR block for the pods secondary range"
  type        = string
  default     = "10.4.0.0/14"
}

variable "services_cidr" {
  description = "CIDR block for the services secondary range"
  type        = string
  default     = "10.0.32.0/20"
}

variable "enable_nat_gateway" {
  description = "Enable Cloud NAT for private subnets"
  type        = bool
  default     = true
}
