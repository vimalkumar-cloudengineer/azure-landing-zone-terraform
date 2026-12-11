output "aks_cluster_name" {
  description = "Name of the AKS cluster."
  value       = module.aks.name
}

output "aks_oidc_issuer_url" {
  description = "OIDC issuer for workload identity federation."
  value       = module.aks.oidc_issuer_url
}

output "container_registry_login_server" {
  description = "Login server of the private container registry."
  value       = azurerm_container_registry.platform.login_server
}

output "key_vault_uri" {
  description = "URI of the platform Key Vault."
  value       = azurerm_key_vault.platform.vault_uri
}

output "alb_controller_client_id" {
  description = "Client ID for the ALB Controller service account annotation."
  value       = azurerm_user_assigned_identity.alb_controller.client_id
}

output "app_gateway_for_containers_id" {
  description = "ID of Application Gateway for Containers, referenced from Gateway API resources."
  value       = azurerm_application_load_balancer.platform.id
}
