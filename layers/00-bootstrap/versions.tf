terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.14.0, < 5.0.0"
    }
  }

  # First run uses local state, because the storage account does not exist yet.
  # After the first apply, uncomment this block and run:
  #   terraform init -migrate-state -backend-config=backend.hcl
  # backend "azurerm" {}
}

provider "azurerm" {
  features {}

  subscription_id     = var.subscription_id
  storage_use_azuread = true
}
