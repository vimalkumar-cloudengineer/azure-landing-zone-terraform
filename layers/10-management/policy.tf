module "policy_baseline" {
  source = "../../modules/policy-baseline"

  definition_management_group_id = azurerm_management_group.root.id
  assignment_management_group_id = azurerm_management_group.root.id
  allowed_locations              = var.allowed_locations
  enforce                        = var.policy_enforce
}
