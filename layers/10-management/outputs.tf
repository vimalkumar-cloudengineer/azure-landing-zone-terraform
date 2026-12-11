output "management_group_ids" {
  description = "Map of management group key to ID."
  value       = merge({ root = azurerm_management_group.root.id }, local.management_group_ids)
}

output "log_analytics_workspace_id" {
  description = "ID of the central Log Analytics workspace. Pass it to the connectivity and workload layers."
  value       = azurerm_log_analytics_workspace.central.id
}

output "aks_admins_group_object_id" {
  description = "Object ID of the AKS administrators group."
  value       = azuread_group.privileged["aks_admins"].object_id
}

output "policy_initiative_id" {
  description = "ID of the security baseline initiative."
  value       = module.policy_baseline.initiative_id
}
