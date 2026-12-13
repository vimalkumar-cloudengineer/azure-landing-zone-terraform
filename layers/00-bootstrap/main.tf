module "naming" {
  source = "../../modules/naming"

  workload    = "tfstate"
  environment = var.environment
  location    = var.location
}

module "state_backend" {
  source = "../../modules/state-backend"

  resource_group_name           = module.naming.names.resource_group
  storage_account_name          = module.naming.names.storage_account
  location                      = var.location
  containers                    = var.state_containers
  public_network_access_enabled = var.public_network_access_enabled
  allowed_ip_ranges             = var.allowed_ip_ranges
  contributor_principal_ids     = var.state_contributor_principal_ids
  tags                          = var.tags
}
