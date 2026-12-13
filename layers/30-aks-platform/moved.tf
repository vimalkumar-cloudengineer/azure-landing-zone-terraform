# Keeps deployments made before the module refactor (v1) in place.
moved {
  from = azurerm_container_registry.platform
  to   = module.container_registry.azurerm_container_registry.this
}

moved {
  from = azurerm_private_endpoint.registry
  to   = module.container_registry.azurerm_private_endpoint.this
}

moved {
  from = azurerm_role_assignment.kubelet_acr_pull
  to   = module.container_registry.azurerm_role_assignment.pull["aks-kubelet"]
}

moved {
  from = azurerm_key_vault.platform
  to   = module.key_vault.azurerm_key_vault.this
}

moved {
  from = azurerm_private_endpoint.key_vault
  to   = module.key_vault.azurerm_private_endpoint.this
}

moved {
  from = azurerm_monitor_diagnostic_setting.key_vault
  to   = module.key_vault.azurerm_monitor_diagnostic_setting.this[0]
}

moved {
  from = azurerm_application_load_balancer.platform
  to   = module.ingress.azurerm_application_load_balancer.this
}

moved {
  from = azurerm_application_load_balancer_subnet_association.platform
  to   = module.ingress.azurerm_application_load_balancer_subnet_association.this
}

moved {
  from = azurerm_application_load_balancer_frontend.default
  to   = module.ingress.azurerm_application_load_balancer_frontend.this["default"]
}

moved {
  from = azurerm_user_assigned_identity.alb_controller
  to   = module.ingress.azurerm_user_assigned_identity.controller
}

moved {
  from = azurerm_federated_identity_credential.alb_controller
  to   = module.ingress.azurerm_federated_identity_credential.controller
}

moved {
  from = azurerm_role_assignment.alb_config_manager
  to   = module.ingress.azurerm_role_assignment.configuration_manager
}

moved {
  from = azurerm_role_assignment.alb_subnet
  to   = module.ingress.azurerm_role_assignment.subnet
}
