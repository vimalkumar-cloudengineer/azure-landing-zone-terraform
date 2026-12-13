output "oidc_issuer_url" {
  description = "Issuer for workload identity federation."
  value       = module.aks.oidc_issuer_url
}
