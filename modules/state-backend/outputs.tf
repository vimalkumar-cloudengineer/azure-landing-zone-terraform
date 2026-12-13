output "resource_group_name" {
  description = "Resource group that holds the state storage account."
  value       = azurerm_resource_group.this.name
}

output "storage_account_id" {
  description = "ID of the state storage account."
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Name of the state storage account."
  value       = azurerm_storage_account.this.name
}

output "containers" {
  description = "Names of the state containers."
  value       = sort([for c in azurerm_storage_container.this : c.name])
}
