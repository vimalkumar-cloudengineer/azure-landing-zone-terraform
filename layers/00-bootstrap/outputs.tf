output "resource_group_name" {
  description = "Resource group that holds the state storage account."
  value       = azurerm_resource_group.state.name
}

output "storage_account_name" {
  description = "Storage account for Terraform state."
  value       = azurerm_storage_account.state.name
}

output "containers" {
  description = "State containers, one per layer."
  value       = sort([for c in azurerm_storage_container.state : c.name])
}
