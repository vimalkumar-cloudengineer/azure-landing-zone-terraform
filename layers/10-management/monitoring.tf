module "naming" {
  source = "../../modules/naming"

  workload    = "mgmt"
  environment = var.environment
  location    = var.location
}

resource "azurerm_resource_group" "management" {
  name     = module.naming.names.resource_group
  location = var.location
  tags     = var.tags
}

resource "azurerm_log_analytics_workspace" "central" {
  name                = module.naming.names.log_analytics_workspace
  location            = azurerm_resource_group.management.location
  resource_group_name = azurerm_resource_group.management.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}
