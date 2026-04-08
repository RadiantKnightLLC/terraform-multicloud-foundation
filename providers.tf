provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      managed-by = "terraform"
      initiative = "gitops-finops-showcase"
    }
  }
}

# Data source for EKS cluster authentication
provider "kubernetes" {
  host                   = module.aws_eks_cluster.cluster_endpoint
  cluster_ca_certificate = base64decode(module.aws_eks_cluster.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.aws_eks_cluster.cluster_name]
  }
}

variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}
