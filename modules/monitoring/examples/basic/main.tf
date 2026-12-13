resource "azurerm_resource_group" "example" {
  name     = "rg-mgmt-dev-cin-001"
  location = "centralindia"
}

module "monitoring" {
  source = "../.."

  name                = "log-mgmt-dev-cin-001"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  retention_in_days   = 30
  daily_quota_gb      = 5

  alert_email_receivers = {
    platform-team = "platform-team@example.com"
  }
}

output "workspace_id" {
  description = "ID of the Log Analytics workspace."
  value       = module.monitoring.workspace_id
}
