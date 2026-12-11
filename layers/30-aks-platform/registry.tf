resource "azurerm_container_registry" "platform" {
  #checkov:skip=CKV_AZURE_163:Image vulnerability scanning comes from Defender for Containers at subscription level.
  #checkov:skip=CKV_AZURE_165:Single-region platform. Add geo-replication when a second region is added.
  name                          = local.names.container_registry
  resource_group_name           = azurerm_resource_group.platform.name
  location                      = var.location
  sku                           = "Premium"
  admin_enabled                 = false
  anonymous_pull_enabled        = false
  public_network_access_enabled = false
  network_rule_bypass_option    = "None"
  zone_redundancy_enabled       = true
  data_endpoint_enabled         = true
  quarantine_policy_enabled     = true
  trust_policy_enabled          = true
  retention_policy_in_days      = 7
  tags                          = var.tags
}

resource "azurerm_private_endpoint" "registry" {
  name                = "${local.names.private_endpoint}-cr"
  location            = var.location
  resource_group_name = azurerm_resource_group.platform.name
  subnet_id           = module.spoke.subnet_ids["private-endpoints"]
  tags                = var.tags

  private_service_connection {
    name                           = "registry"
    private_connection_resource_id = azurerm_container_registry.platform.id
    subresource_names              = ["registry"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [local.dns_zone.acr]
  }
}

# Nodes pull images with their managed identity. No registry passwords.
resource "azurerm_role_assignment" "kubelet_acr_pull" {
  scope                = azurerm_container_registry.platform.id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_object_id
}
