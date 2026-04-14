# Azure Location
variable "azure_location" {
  description = "Azure region for resource deployment"
  type        = string
  default     = "eastus"
}

# Resource Group
variable "resource_group_name" {
  description = "Name of the existing resource group"
  type        = string
  default     = "gitops-finops-rg"
}

# Cluster Configuration
variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "gitops-finops-aks-dev"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.29"
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster"
  type        = string
  default     = "gitops-finops-aks-dev"
}

# VNet Configuration
variable "vnet_cidr" {
  description = "CIDR block for the VNet"
  type        = string
  default     = "10.1.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the AKS subnet"
  type        = string
  default     = "10.1.1.0/24"
}

# Node Pool Configuration
variable "node_pool_name" {
  description = "Name of the default node pool"
  type        = string
  default     = "default"
}

variable "node_vm_size" {
  description = "VM size for worker nodes"
  type        = string
  default     = "Standard_B2s"
}

variable "node_count" {
  description = "Initial number of nodes"
  type        = number
  default     = 2
}

variable "node_min_count" {
  description = "Minimum number of nodes"
  type        = number
  default     = 2
}

variable "node_max_count" {
  description = "Maximum number of nodes"
  type        = number
  default     = 3
}

variable "enable_auto_scaling" {
  description = "Enable cluster auto-scaling"
  type        = bool
  default     = true
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB for nodes"
  type        = number
  default     = 30
}

# Network Configuration
variable "network_plugin" {
  description = "Network plugin for AKS"
  type        = string
  default     = "azure"
}

variable "load_balancer_sku" {
  description = "Load balancer SKU"
  type        = string
  default     = "standard"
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
