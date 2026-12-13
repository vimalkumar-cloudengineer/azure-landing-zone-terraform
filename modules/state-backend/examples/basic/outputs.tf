output "storage_account_name" {
  description = "Storage account to use in backend.hcl."
  value       = module.state_backend.storage_account_name
}
