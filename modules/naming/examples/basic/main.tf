module "naming" {
  source = "../.."

  workload    = "app"
  environment = "dev"
  location    = "centralindia"
}
