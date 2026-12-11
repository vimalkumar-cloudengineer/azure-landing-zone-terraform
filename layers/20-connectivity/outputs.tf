output "hub_virtual_network_id" {
  description = "Pass to workload layers for peering."
  value       = module.hub_network.virtual_network_id
}

output "firewall_private_ip" {
  description = "Next hop and DNS server for the spokes."
  value       = module.hub_network.firewall_private_ip
}

output "firewall_policy_id" {
  description = "Firewall policy ID for workload rule collection groups."
  value       = module.hub_network.firewall_policy_id
}

output "private_dns_zone_ids" {
  description = "Map of private DNS zone name to ID."
  value       = module.hub_network.private_dns_zone_ids
}
