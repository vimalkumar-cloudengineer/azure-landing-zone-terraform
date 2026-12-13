output "id" {
  description = "ID of Application Gateway for Containers, referenced from Gateway API resources."
  value       = azurerm_application_load_balancer.this.id
}

output "frontend_fqdns" {
  description = "Map of frontend name to its generated FQDN."
  value       = { for name, fe in azurerm_application_load_balancer_frontend.this : name => fe.fully_qualified_domain_name }
}

output "controller_client_id" {
  description = "Client ID for the ALB Controller service account annotation."
  value       = azurerm_user_assigned_identity.controller.client_id
}
