data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

resource "azurerm_kubernetes_cluster" "main" {
  name                = var.cluster_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  dns_prefix          = var.dns_prefix != null ? var.dns_prefix : "${var.cluster_name}-dns"
  kubernetes_version  = var.kubernetes_version

  default_node_pool {
    name                = var.node_pool_name
    vm_size             = var.node_vm_size
    node_count          = var.node_count
    vnet_subnet_id      = var.vnet_subnet_id
    min_count           = var.node_min_count
    max_count           = var.node_max_count
    enable_auto_scaling = var.enable_auto_scaling
    os_disk_size_gb     = var.os_disk_size_gb
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = var.network_plugin
    load_balancer_sku = var.load_balancer_sku
  }

  tags = var.tags

  lifecycle {
    ignore_changes = [
      default_node_pool[0].node_count,
    ]
  }
}

# Grant the AKS managed identity Network Contributor on the subnet
resource "azurerm_role_assignment" "aks_subnet" {
  count                = var.enable_subnet_role_assignment ? 1 : 0
  principal_id         = azurerm_kubernetes_cluster.main.identity[0].principal_id
  role_definition_name = "Network Contributor"
  scope                = var.vnet_subnet_id
}
