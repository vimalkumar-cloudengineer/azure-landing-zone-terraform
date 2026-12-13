resource "azurerm_resource_group" "example" {
  name     = "rg-aks-dev-cin-001"
  location = "centralindia"
}

# A small dev cluster with one workload pool. Networking comes from the
# spoke-network module and the API server zone from the hub.
module "aks" {
  source = "../.."

  name                = "aks-app-dev-cin-001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name

  node_subnet_id      = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-dev-cin-001/providers/Microsoft.Network/virtualNetworks/vnet-app-dev-cin-001/subnets/snet-aks"
  virtual_network_id  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-dev-cin-001/providers/Microsoft.Network/virtualNetworks/vnet-app-dev-cin-001"
  route_table_id      = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app-dev-cin-001/providers/Microsoft.Network/routeTables/rt-app-dev-cin-001"
  private_dns_zone_id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-hub-dev-cin-001/providers/Microsoft.Network/privateDnsZones/privatelink.centralindia.azmk8s.io"

  admin_group_object_ids     = ["44444444-4444-4444-4444-444444444444"]
  log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mgmt-dev-cin-001/providers/Microsoft.OperationalInsights/workspaces/log-mgmt-dev-cin-001"

  system_node_pool = {
    min_count = 1
    max_count = 3
  }

  user_node_pools = {
    apps = {
      min_count = 1
      max_count = 5
      labels    = { workload = "apps" }
    }
  }
}

output "oidc_issuer_url" {
  description = "Issuer for workload identity federation."
  value       = module.aks.oidc_issuer_url
}
