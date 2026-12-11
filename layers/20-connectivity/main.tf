module "naming" {
  source = "../../modules/naming"

  workload    = "hub"
  environment = var.environment
  location    = var.location
}

resource "azurerm_resource_group" "hub" {
  name     = module.naming.names.resource_group
  location = var.location
  tags     = var.tags
}

module "hub_network" {
  source = "../../modules/hub-network"

  name_suffix                = module.naming.suffix
  location                   = var.location
  resource_group_name        = azurerm_resource_group.hub.name
  address_space              = var.hub_address_space
  subnet_prefixes            = var.hub_subnet_prefixes
  spoke_address_spaces       = var.spoke_address_spaces
  firewall_sku_tier          = var.firewall_sku_tier
  private_dns_zones          = var.private_dns_zones
  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = var.tags
}
