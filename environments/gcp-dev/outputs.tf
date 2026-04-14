# GCP Development Environment Outputs

# VPC Outputs
output "network_id" {
  description = "ID of the VPC"
  value       = module.gcp_vpc.network_id
}

output "subnet_id" {
  description = "ID of the subnetwork"
  value       = module.gcp_vpc.subnet_id
}

output "pods_range_name" {
  description = "Name of the pods secondary range"
  value       = module.gcp_vpc.pods_range_name
}

output "services_range_name" {
  description = "Name of the services secondary range"
  value       = module.gcp_vpc.services_range_name
}

# GKE Cluster Outputs
output "cluster_name" {
  description = "GKE cluster name"
  value       = module.gcp_gke_cluster.cluster_name
}

output "cluster_endpoint" {
  description = "GKE cluster API endpoint"
  value       = module.gcp_gke_cluster.cluster_endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Cluster CA certificate (base64)"
  value       = module.gcp_gke_cluster.cluster_ca_certificate
  sensitive   = true
}

output "cluster_location" {
  description = "GKE cluster location"
  value       = module.gcp_gke_cluster.cluster_location
}

output "node_pool_name" {
  description = "Name of the node pool"
  value       = module.gcp_gke_cluster.node_pool_name
}

output "workload_identity_pool" {
  description = "Workload Identity pool"
  value       = module.gcp_gke_cluster.workload_identity_pool
}

output "kubeconfig_command" {
  description = "Command to configure kubectl"
  value       = module.gcp_gke_cluster.kubeconfig_command
}

# Common Tags Output
output "common_tags" {
  description = "Common tags/labels applied to all resources"
  value       = module.common_tags.all_tags
}
