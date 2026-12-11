variable "name_suffix" {
  description = "Name suffix from the naming module, for example aks-prod-cin-001."
  type        = string
}

variable "location" {
  description = "Azure region for the spoke."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group for the spoke network."
  type        = string
}

variable "address_space" {
  description = "Address space of the spoke virtual network."
  type        = list(string)
}

variable "subnets" {
  description = <<-EOT
    Subnets to create. Every subnet gets its own NSG. Set route_to_firewall to send
    0.0.0.0/0 through the hub firewall, and delegation for services that need one,
    such as Application Gateway for Containers.
  EOT
  type = map(object({
    address_prefix                    = string
    route_to_firewall                 = optional(bool, true)
    private_endpoint_network_policies = optional(string, "Disabled")
    delegation                        = optional(string)
  }))
}

variable "hub_virtual_network_id" {
  description = "ID of the hub virtual network to peer with."
  type        = string
}

variable "firewall_private_ip" {
  description = "Private IP of the hub firewall, used as next hop and as DNS server."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
