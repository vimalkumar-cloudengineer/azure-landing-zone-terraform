terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.14.0, < 5.0.0"
    }
  }

  backend "azurerm" {}
}

# Workload subscription.
provider "azurerm" {
  features {}

  subscription_id     = var.workload_subscription_id
  storage_use_azuread = true
}

# Connectivity subscription, for the hub side of the peering.
provider "azurerm" {
  alias = "connectivity"
  features {}

  subscription_id     = var.connectivity_subscription_id
  storage_use_azuread = true
}
