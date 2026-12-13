data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "example" {
  name     = "rg-app-dev-cin-001"
  location = "centralindia"
}

module "key_vault" {
  source = "../.."

  name                = "kv-app-dev-cin-001"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  private_endpoint = {
    subnet_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-dev-cin-001/providers/Microsoft.Network/virtualNetworks/vnet-app-dev-cin-001/subnets/snet-private-endpoints"
    private_dns_zone_id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-hub-dev-cin-001/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
  }

  # A workload identity that reads secrets through the Secrets Store CSI driver.
  role_assignments = {
    app-secrets = {
      principal_id = "77777777-7777-7777-7777-777777777777"
      role         = "Key Vault Secrets User"
    }
  }
}

output "vault_uri" {
  description = "Key Vault URI."
  value       = module.key_vault.vault_uri
}
