output "workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_customer_id" {
  description = "Workspace (customer) ID used by agents."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}

output "action_group_id" {
  description = "ID of the platform action group, or null when no receivers are set."
  value       = one(azurerm_monitor_action_group.platform[*].id)
}
