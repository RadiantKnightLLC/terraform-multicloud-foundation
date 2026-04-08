# AWS Development Environment EKS Cluster
# This configuration deploys a cost-optimized EKS cluster for development purposes

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = module.common_tags.all_tags
  }
}

# Common Tags Module
module "common_tags" {
  source = "../../modules/common-tags"

  environment   = var.environment
  owner         = var.owner
  cost_center   = var.cost_center
  initiative    = var.initiative
  offhours      = var.offhours
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  name                    = var.cluster_name
  vpc_cidr                = var.vpc_cidr
  cluster_name            = var.cluster_name
  availability_zone_count = var.availability_zone_count
  enable_nat_gateway      = true
  single_nat_gateway      = true  # Cost optimization for dev
  tags                    = module.common_tags.all_tags
}

# EKS Cluster Module
module "aws_eks_cluster" {
  source = "../../modules/aws-eks-cluster"

  cluster_name     = var.cluster_name
  kubernetes_version = var.kubernetes_version
  aws_region       = var.aws_region
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.private_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  cluster_endpoint_private_access = true
  cluster_endpoint_public_access  = true
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  cluster_enabled_log_types    = var.cluster_enabled_log_types
  cluster_log_retention_days   = var.cluster_log_retention_days

  eks_managed_node_groups = {
    default = {
      name           = "default-node-group"
      instance_types = var.node_instance_types
      
      scaling_config = {
        desired_size = var.node_desired_size
        min_size     = var.node_min_size
        max_size     = var.node_max_size
      }

      labels = {
        workload = "general"
        environment = var.environment
      }

      tags = module.common_tags.all_tags
    }
  }

  tags = module.common_tags.all_tags
}
