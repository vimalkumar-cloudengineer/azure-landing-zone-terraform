output "virtual_network_id" {
  description = "ID of the spoke virtual network."
  value       = azurerm_virtual_network.spoke.id
}

output "subnet_ids" {
  description = "Map of subnet key to subnet ID."
  value       = { for key, subnet in azurerm_subnet.this : key => subnet.id }
}

output "route_table_id" {
  description = "ID of the route table that sends outbound traffic through the firewall."
  value       = azurerm_route_table.to_firewall.id
}
