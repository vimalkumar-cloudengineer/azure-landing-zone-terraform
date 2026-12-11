output "suffix" {
  description = "Shared name suffix: <workload>-<environment>-<region>-<instance>."
  value       = local.suffix
}

output "region_short" {
  description = "Short region code used in names."
  value       = local.region
}

output "names" {
  description = "Resource names for the common resource types."
  value = {
    resource_group          = "rg-${local.suffix}"
    virtual_network         = "vnet-${local.suffix}"
    network_security_group  = "nsg-${local.suffix}"
    route_table             = "rt-${local.suffix}"
    firewall                = "afw-${local.suffix}"
    firewall_policy         = "afwp-${local.suffix}"
    public_ip               = "pip-${local.suffix}"
    log_analytics_workspace = "log-${local.suffix}"
    kubernetes_cluster      = "aks-${local.suffix}"
    user_assigned_identity  = "id-${local.suffix}"
    private_endpoint        = "pep-${local.suffix}"
    app_gateway_containers  = "agc-${local.suffix}"
    key_vault               = substr("kv-${local.suffix}", 0, 24)
    storage_account         = substr("st${local.compact_suffix}", 0, 24)
    container_registry      = substr("cr${local.compact_suffix}", 0, 50)
  }
}
