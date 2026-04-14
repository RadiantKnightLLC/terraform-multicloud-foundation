# Azure Development Environment Configuration

# Azure Configuration
azure_location        = "eastus"
resource_group_name   = "gitops-finops-rg"

# Cluster Configuration
cluster_name       = "gitops-finops-aks-dev"
kubernetes_version = "1.33"
dns_prefix         = "gitops-finops-aks-dev"

# VNet Configuration
vnet_cidr   = "10.1.0.0/16"
subnet_cidr = "10.1.1.0/24"

# Node Pool Configuration
node_pool_name      = "default"
node_vm_size        = "Standard_DC2ads_v5"
node_count          = 1
node_min_count      = 1
node_max_count      = 2
enable_auto_scaling = true
os_disk_size_gb     = 30

# Network Configuration
network_plugin    = "azure"
load_balancer_sku = "standard"

# Tagging Configuration
environment = "dev"
owner       = "platform-team"
cost_center = "engineering"
initiative  = "gitops-finops-showcase"
offhours    = "on"
