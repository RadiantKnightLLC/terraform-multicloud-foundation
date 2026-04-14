# Azure Development Environment Outputs

# VNet Outputs
output "vnet_id" {
  description = "ID of the VNet"
  value       = module.azure_vnet.vnet_id
}

output "vnet_name" {
  description = "Name of the VNet"
  value       = module.azure_vnet.vnet_name
}

output "subnet_id" {
  description = "ID of the AKS subnet"
  value       = module.azure_vnet.subnet_id
}

output "subnet_name" {
  description = "Name of the AKS subnet"
  value       = module.azure_vnet.subnet_name
}

# AKS Cluster Outputs
output "cluster_name" {
  description = "Name of the AKS cluster"
  value       = module.azure_aks_cluster.cluster_name
}

output "cluster_id" {
  description = "ID of the AKS cluster"
  value       = module.azure_aks_cluster.cluster_id
}

output "cluster_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = module.azure_aks_cluster.cluster_fqdn
}

output "kubeconfig_command" {
  description = "Command to configure kubectl"
  value       = module.azure_aks_cluster.kubeconfig_command
}

output "node_resource_group" {
  description = "Resource group containing AKS node resources"
  value       = module.azure_aks_cluster.node_resource_group
}

output "principal_id" {
  description = "Principal ID of the system-assigned managed identity"
  value       = module.azure_aks_cluster.principal_id
}

# Common Tags Output
output "common_tags" {
  description = "Common tags applied to all resources"
  value       = module.common_tags.all_tags
}
