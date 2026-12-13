# Keeps deployments made before the module refactor (v1) in place.
moved {
  from = azurerm_resource_group.state
  to   = module.state_backend.azurerm_resource_group.this
}

moved {
  from = azurerm_management_lock.state
  to   = module.state_backend.azurerm_management_lock.this[0]
}

moved {
  from = azurerm_storage_account.state
  to   = module.state_backend.azurerm_storage_account.this
}

moved {
  from = azurerm_storage_container.state
  to   = module.state_backend.azurerm_storage_container.this
}
