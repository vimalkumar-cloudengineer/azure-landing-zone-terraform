output "controller_client_id" {
  description = "Annotate the ALB Controller service account with this client ID."
  value       = module.ingress.controller_client_id
}
