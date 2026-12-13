module "naming" {
  source = "../.."

  workload    = "app"
  environment = "dev"
  location    = "centralindia"
}

output "names" {
  description = "Generated names, for example rg-app-dev-cin-001."
  value       = module.naming.names
}
