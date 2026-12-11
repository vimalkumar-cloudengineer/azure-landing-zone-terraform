output "initiative_id" {
  description = "ID of the security baseline initiative."
  value       = azurerm_management_group_policy_set_definition.baseline.id
}

output "assignment_id" {
  description = "ID of the initiative assignment."
  value       = azurerm_management_group_policy_assignment.baseline.id
}
