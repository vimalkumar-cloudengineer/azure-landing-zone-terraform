variable "connectivity_subscription_id" {
  description = "Subscription that holds the hub network."
  type        = string
}

variable "location" {
  description = "Azure region for the hub."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
  default     = "prod"
}

variable "hub_address_space" {
  description = "Address space of the hub virtual network."
  type        = list(string)
}

variable "hub_subnet_prefixes" {
  description = "Prefixes for AzureFirewallSubnet and, optionally, GatewaySubnet."
  type = object({
    firewall = string
    gateway  = optional(string)
  })
}

variable "spoke_address_spaces" {
  description = "Address ranges of all spokes allowed outbound through the firewall."
  type        = list(string)
}

variable "firewall_sku_tier" {
  description = "Azure Firewall tier: Standard or Premium."
  type        = string
  default     = "Premium"
}

variable "private_dns_zones" {
  description = "Private DNS zones to host in the hub."
  type        = set(string)
}

variable "log_analytics_workspace_id" {
  description = "Central workspace from the management layer."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
