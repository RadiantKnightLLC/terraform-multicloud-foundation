locals {
  common_tags = {
    environment = var.environment
    owner       = var.owner
    cost-center = var.cost_center
    initiative  = var.initiative
    managed-by  = "terraform"
    offhours    = var.offhours
  }

  # Merge with any additional tags
  all_tags = merge(local.common_tags, var.additional_tags)
}
