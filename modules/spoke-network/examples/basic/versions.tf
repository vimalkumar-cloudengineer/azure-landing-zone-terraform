terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.14.0, < 5.0.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = "00000000-0000-0000-0000-000000000000"
}

# The hub lives in another subscription.
provider "azurerm" {
  alias = "hub"
  features {}

  subscription_id = "22222222-2222-2222-2222-222222222222"
}
