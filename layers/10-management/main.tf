module "naming" {
  source = "../../modules/naming"

  workload    = "mgmt"
  environment = var.environment
  location    = var.location
}

module "management_groups" {
  source = "../../modules/management-groups"

  root                   = var.root_management_group
  subscription_placement = var.subscription_placement
}

module "policy_baseline" {
  source = "../../modules/policy-baseline"

  definition_management_group_id = module.management_groups.root_id
  assignment_management_group_id = module.management_groups.root_id
  allowed_locations              = var.allowed_locations
  enforce                        = var.policy_enforce
}

resource "azurerm_resource_group" "management" {
  name     = module.naming.names.resource_group
  location = var.location
  tags     = var.tags
}

module "monitoring" {
  source = "../../modules/monitoring"

  name                  = module.naming.names.log_analytics_workspace
  resource_group_name   = azurerm_resource_group.management.name
  location              = var.location
  retention_in_days     = var.log_retention_days
  alert_email_receivers = var.alert_email_receivers
  tags                  = var.tags
}

module "identity_rbac" {
  source = "../../modules/identity-rbac"

  group_name_prefix        = "grp-${var.root_management_group.name}"
  scope_id                 = module.management_groups.root_id
  pim_eligibility_days     = var.pim_eligibility_days
  conditional_access_state = var.conditional_access_state

  groups = {
    platform-admins = {
      description    = "Platform administrators"
      standing_roles = ["Reader"]
      eligible_roles = ["Owner"]
      privileged     = true
    }
    aks-admins = {
      description = "AKS cluster administrators"
      privileged  = true
    }
  }
}
