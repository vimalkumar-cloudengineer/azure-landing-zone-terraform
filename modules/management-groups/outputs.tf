output "root_id" {
  description = "ID of the top-level management group."
  value       = azurerm_management_group.root.id
}

output "ids" {
  description = "Map of management group key (including root) to ID."
  value       = local.ids
}
