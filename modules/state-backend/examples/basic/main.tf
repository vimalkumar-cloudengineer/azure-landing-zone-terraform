module "state_backend" {
  source = "../.."

  resource_group_name  = "rg-tfstate-dev-cin-001"
  storage_account_name = "sttfstatedevcin001"
  location             = "centralindia"
  containers           = ["platform", "workloads"]

  contributor_principal_ids = {
    pipeline = "11111111-1111-1111-1111-111111111111"
  }

  tags = {
    environment = "dev"
  }
}

output "storage_account_name" {
  description = "Storage account to use in backend.hcl."
  value       = module.state_backend.storage_account_name
}
