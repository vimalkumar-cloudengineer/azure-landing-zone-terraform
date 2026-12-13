resource "azurerm_resource_group" "example" {
  name     = "rg-app-dev-cin-001"
  location = "centralindia"
}

module "container_registry" {
  source = "../.."

  name                = "crappdevcin001"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location

  private_endpoint = {
    subnet_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-dev-cin-001/providers/Microsoft.Network/virtualNetworks/vnet-app-dev-cin-001/subnets/snet-private-endpoints"
    private_dns_zone_id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-hub-dev-cin-001/providers/Microsoft.Network/privateDnsZones/privatelink.azurecr.io"
  }

  pull_principal_ids = {
    aks-kubelet = "55555555-5555-5555-5555-555555555555"
  }

  push_principal_ids = {
    build-pipeline = "66666666-6666-6666-6666-666666666666"
  }
}

output "login_server" {
  description = "Registry login server."
  value       = module.container_registry.login_server
}
