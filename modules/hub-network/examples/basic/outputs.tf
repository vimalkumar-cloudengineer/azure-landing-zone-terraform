output "firewall_private_ip" {
  description = "Next hop for spokes."
  value       = module.hub_network.firewall_private_ip
}
