resource "azurerm_resource_group" "example" {
  name     = "rg-app-dev-cin-001"
  location = "centralindia"
}

module "spoke" {
  source = "../.."

  providers = {
    azurerm     = azurerm
    azurerm.hub = azurerm.hub
  }

  name_suffix            = "app-dev-cin-001"
  location               = azurerm_resource_group.example.location
  resource_group_name    = azurerm_resource_group.example.name
  address_space          = ["10.110.0.0/16"]
  hub_virtual_network_id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-hub-dev-cin-001/providers/Microsoft.Network/virtualNetworks/vnet-hub-dev-cin-001"
  firewall_private_ip    = "10.100.0.4"

  subnets = {
    app = {
      address_prefix = "10.110.0.0/24"
    }
    private-endpoints = {
      address_prefix                    = "10.110.1.0/24"
      route_to_firewall                 = false
      private_endpoint_network_policies = "Enabled"
    }
  }
}

output "subnet_ids" {
  description = "IDs of the spoke subnets."
  value       = module.spoke.subnet_ids
}
