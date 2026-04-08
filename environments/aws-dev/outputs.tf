# AWS Development Environment Outputs

# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.vpc.public_subnet_ids
}

# EKS Cluster Outputs
output "cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = module.aws_eks_cluster.cluster_endpoint
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.aws_eks_cluster.cluster_name
}

output "cluster_arn" {
  description = "EKS cluster ARN"
  value       = module.aws_eks_cluster.cluster_arn
}

output "cluster_version" {
  description = "Kubernetes version"
  value       = module.aws_eks_cluster.cluster_version
}

output "cluster_certificate_authority_data" {
  description = "Cluster CA certificate (base64)"
  value       = module.aws_eks_cluster.cluster_certificate_authority_data
  sensitive   = true
}

output "kubeconfig_command" {
  description = "Command to configure kubectl"
  value       = module.aws_eks_cluster.kubeconfig_command
}

output "node_security_group_id" {
  description = "Security group ID for worker nodes"
  value       = module.aws_eks_cluster.node_security_group_id
}

output "oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA"
  value       = module.aws_eks_cluster.oidc_provider_arn
}

output "cluster_iam_role_arn" {
  description = "IAM role ARN of the EKS cluster"
  value       = module.aws_eks_cluster.cluster_iam_role_arn
}

output "node_iam_role_arn" {
  description = "IAM role ARN of the node group"
  value       = module.aws_eks_cluster.node_iam_role_arn
}

# Common Tags Output
output "common_tags" {
  description = "Common tags applied to all resources"
  value       = module.common_tags.all_tags
}
