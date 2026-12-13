resource "azurerm_resource_group" "example" {
  name     = "rg-hub-dev-cin-001"
  location = "centralindia"
}

# Standard tier keeps a dev hub cheaper. Production uses Premium for IDPS.
module "hub_network" {
  source = "../.."

  name_suffix          = "hub-dev-cin-001"
  location             = azurerm_resource_group.example.location
  resource_group_name  = azurerm_resource_group.example.name
  address_space        = ["10.100.0.0/22"]
  firewall_sku_tier    = "Standard"
  spoke_address_spaces = ["10.110.0.0/16"]

  subnet_prefixes = {
    firewall = "10.100.0.0/26"
  }

  log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mgmt-dev-cin-001/providers/Microsoft.OperationalInsights/workspaces/log-mgmt-dev-cin-001"
}

output "firewall_private_ip" {
  description = "Next hop for spokes."
  value       = module.hub_network.firewall_private_ip
}
