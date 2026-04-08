# AWS Region
variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-west-2"
}

# Cluster Configuration
variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "gitops-finops-dev"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.28"
}

# VPC Configuration
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zone_count" {
  description = "Number of AZs to use"
  type        = number
  default     = 2
}

# Node Group Configuration
variable "node_instance_types" {
  description = "Instance types for worker nodes"
  type        = list(string)
  default     = ["t3.medium"]
}

# AL2023 Node Group Configuration
# NOTE: Migrated from deprecated Amazon Linux 2 (AL2)
# AWS AL2 support ends Nov 26, 2025
variable "al2023_node_desired_size" {
  description = "Desired number of AL2023 nodes"
  type        = number
  default     = 2
}

variable "al2023_node_min_size" {
  description = "Minimum number of AL2023 nodes"
  type        = number
  default     = 1
}

variable "al2023_node_max_size" {
  description = "Maximum number of AL2023 nodes"
  type        = number
  default     = 3
}

# Cluster Endpoint Configuration
variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to access public endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# Logging Configuration
variable "cluster_enabled_log_types" {
  description = "Control plane log types to enable"
  type        = list(string)
  default     = ["api", "audit", "authenticator"]
}

variable "cluster_log_retention_days" {
  description = "CloudWatch log retention period"
  type        = number
  default     = 3
}

# Tagging Variables
variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Resource owner/team"
  type        = string
  default     = "platform-team"
}

variable "cost_center" {
  description = "Cost center for billing"
  type        = string
  default     = "engineering"
}

variable "initiative" {
  description = "Project initiative"
  type        = string
  default     = "gitops-finops-showcase"
}

variable "offhours" {
  description = "Enable off-hours shutdown"
  type        = string
  default     = "on"
}
