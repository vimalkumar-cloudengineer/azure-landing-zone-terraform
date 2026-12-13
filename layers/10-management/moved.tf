# Keeps deployments made before the module refactor (v1) in place.
moved {
  from = azurerm_management_group.root
  to   = module.management_groups.azurerm_management_group.root
}

moved {
  from = azurerm_management_group.level_1
  to   = module.management_groups.azurerm_management_group.level_1
}

moved {
  from = azurerm_management_group.level_2
  to   = module.management_groups.azurerm_management_group.level_2
}

moved {
  from = azurerm_management_group_subscription_association.this
  to   = module.management_groups.azurerm_management_group_subscription_association.this
}

moved {
  from = azurerm_log_analytics_workspace.central
  to   = module.monitoring.azurerm_log_analytics_workspace.this
}

moved {
  from = azuread_group.privileged["platform_admins"]
  to   = module.identity_rbac.azuread_group.this["platform-admins"]
}

moved {
  from = azuread_group.privileged["aks_admins"]
  to   = module.identity_rbac.azuread_group.this["aks-admins"]
}

moved {
  from = azurerm_role_assignment.platform_reader
  to   = module.identity_rbac.azurerm_role_assignment.standing["platform-admins/Reader"]
}

moved {
  from = time_static.pim_start
  to   = module.identity_rbac.time_static.pim_start
}

moved {
  from = azurerm_pim_eligible_role_assignment.platform_owner
  to   = module.identity_rbac.azurerm_pim_eligible_role_assignment.this["platform-admins/Owner"]
}

moved {
  from = azuread_conditional_access_policy.privileged_mfa
  to   = module.identity_rbac.azuread_conditional_access_policy.privileged_mfa[0]
}
