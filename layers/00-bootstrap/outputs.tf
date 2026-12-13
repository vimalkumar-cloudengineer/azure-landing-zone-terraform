output "resource_group_name" {
  description = "Resource group that holds the state storage account."
  value       = module.state_backend.resource_group_name
}

output "storage_account_name" {
  description = "Storage account for Terraform state."
  value       = module.state_backend.storage_account_name
}

output "containers" {
  description = "State containers, one per layer."
  value       = module.state_backend.containers
}
