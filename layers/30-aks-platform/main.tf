module "naming" {
  source = "../../modules/naming"

  workload    = "aks"
  environment = var.environment
  location    = var.location
}

locals {
  names = module.naming.names

  dns_zone = {
    aks       = var.hub.private_dns_zone_ids["privatelink.${var.location}.azmk8s.io"]
    acr       = var.hub.private_dns_zone_ids["privatelink.azurecr.io"]
    key_vault = var.hub.private_dns_zone_ids["privatelink.vaultcore.azure.net"]
  }
}

resource "azurerm_resource_group" "platform" {
  name     = local.names.resource_group
  location = var.location
  tags     = var.tags
}

module "spoke" {
  source = "../../modules/spoke-network"

  providers = {
    azurerm     = azurerm
    azurerm.hub = azurerm.connectivity
  }

  name_suffix            = module.naming.suffix
  location               = var.location
  resource_group_name    = azurerm_resource_group.platform.name
  address_space          = var.spoke_address_space
  hub_virtual_network_id = var.hub.virtual_network_id
  firewall_private_ip    = var.hub.firewall_private_ip
  tags                   = var.tags

  subnets = {
    nodes = {
      address_prefix = var.subnet_prefixes.nodes
    }
    agc = {
      address_prefix    = var.subnet_prefixes.agc
      route_to_firewall = false
      delegation        = "Microsoft.ServiceNetworking/trafficControllers"
    }
    private-endpoints = {
      address_prefix                    = var.subnet_prefixes.private_endpoints
      route_to_firewall                 = false
      private_endpoint_network_policies = "Enabled"
    }
  }
}

module "aks" {
  source = "../../modules/aks-cluster"

  name                       = local.names.kubernetes_cluster
  location                   = var.location
  resource_group_name        = azurerm_resource_group.platform.name
  kubernetes_version         = var.kubernetes_version
  node_subnet_id             = module.spoke.subnet_ids["nodes"]
  virtual_network_id         = module.spoke.virtual_network_id
  route_table_id             = module.spoke.route_table_id
  private_dns_zone_id        = local.dns_zone.aks
  admin_group_object_ids     = var.aks_admin_group_object_ids
  log_analytics_workspace_id = var.log_analytics_workspace_id
  user_node_pools            = var.user_node_pools
  tags                       = var.tags

  # The route table must be attached to the node subnet before AKS is created
  # with user-defined routing.
  depends_on = [module.spoke]
}
