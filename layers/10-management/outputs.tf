output "management_group_ids" {
  description = "Map of management group key to ID."
  value       = module.management_groups.ids
}

output "log_analytics_workspace_id" {
  description = "ID of the central Log Analytics workspace. Pass it to the connectivity and workload layers."
  value       = module.monitoring.workspace_id
}

output "aks_admins_group_object_id" {
  description = "Object ID of the AKS administrators group."
  value       = module.identity_rbac.group_object_ids["aks-admins"]
}

output "policy_initiative_id" {
  description = "ID of the security baseline initiative."
  value       = module.policy_baseline.initiative_id
}
