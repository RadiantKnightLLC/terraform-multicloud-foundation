# Azure Development Environment AKS Cluster
# This configuration deploys a cost-optimized AKS cluster for development purposes

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  skip_provider_registration = true
}

# Common Tags Module
module "common_tags" {
  source = "../../modules/common-tags"

  environment = var.environment
  owner       = var.owner
  cost_center = var.cost_center
  initiative  = var.initiative
  offhours    = var.offhours
}

# Azure VNet Module
module "azure_vnet" {
  source = "../../modules/azure-vnet"

  cluster_name        = var.cluster_name
  resource_group_name = var.resource_group_name
  vnet_cidr           = var.vnet_cidr
  subnet_cidr         = var.subnet_cidr
  tags                = module.common_tags.all_tags
}

# Azure AKS Cluster Module
module "azure_aks_cluster" {
  source = "../../modules/azure-aks-cluster"

  cluster_name        = var.cluster_name
  resource_group_name = var.resource_group_name
  kubernetes_version  = var.kubernetes_version
  dns_prefix          = var.dns_prefix

  node_pool_name      = var.node_pool_name
  node_vm_size        = var.node_vm_size
  node_count          = var.node_count
  node_min_count      = var.node_min_count
  node_max_count      = var.node_max_count
  enable_auto_scaling = var.enable_auto_scaling
  os_disk_size_gb     = var.os_disk_size_gb
  vnet_subnet_id      = module.azure_vnet.subnet_id

  network_plugin    = var.network_plugin
  load_balancer_sku = var.load_balancer_sku
  enable_subnet_role_assignment = false

  tags = module.common_tags.all_tags
}
