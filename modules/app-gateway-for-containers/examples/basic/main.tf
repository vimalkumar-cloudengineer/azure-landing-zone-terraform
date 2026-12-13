resource "azurerm_resource_group" "example" {
  name     = "rg-aks-dev-cin-001"
  location = "centralindia"
}

module "ingress" {
  source = "../.."

  name                = "agc-app-dev-cin-001"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  subnet_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-dev-cin-001/providers/Microsoft.Network/virtualNetworks/vnet-app-dev-cin-001/subnets/snet-agc"
  oidc_issuer_url     = "https://oidc.example.azure.com/00000000-0000-0000-0000-000000000000/"
  frontends           = ["public", "internal-tools"]
}

output "controller_client_id" {
  description = "Annotate the ALB Controller service account with this client ID."
  value       = module.ingress.controller_client_id
}
