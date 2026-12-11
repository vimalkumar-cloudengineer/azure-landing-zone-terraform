output "virtual_network_id" {
  description = "ID of the hub virtual network."
  value       = azurerm_virtual_network.hub.id
}

output "virtual_network_name" {
  description = "Name of the hub virtual network."
  value       = azurerm_virtual_network.hub.name
}

output "firewall_private_ip" {
  description = "Private IP of Azure Firewall. Spokes use it as next hop and DNS server."
  value       = azurerm_firewall.hub.ip_configuration[0].private_ip_address
}

output "firewall_policy_id" {
  description = "ID of the firewall policy, so workload teams can add their own rule collection groups."
  value       = azurerm_firewall_policy.hub.id
}

output "private_dns_zone_ids" {
  description = "Map of private DNS zone name to zone ID."
  value       = { for name, zone in azurerm_private_dns_zone.this : name => zone.id }
}
