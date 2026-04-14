terraform {
  backend "azurerm" {
    resource_group_name  = "gitops-finops-rg"
    storage_account_name = "gitopshowcase1776117320"
    container_name       = "terraform-state"
    key                  = "environments/azure-dev/terraform.tfstate"
  }
}
