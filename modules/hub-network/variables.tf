variable "name_suffix" {
  description = "Name suffix from the naming module, for example hub-prod-cin-001."
  type        = string
}

variable "location" {
  description = "Azure region for the hub."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group for the hub resources."
  type        = string
}

variable "address_space" {
  description = "Address space of the hub virtual network."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Address prefixes for the hub subnets."
  type = object({
    firewall = string
    gateway  = optional(string)
  })
}

variable "firewall_sku_tier" {
  description = "Azure Firewall tier. Premium adds IDPS and TLS inspection."
  type        = string
  default     = "Premium"

  validation {
    condition     = contains(["Standard", "Premium"], var.firewall_sku_tier)
    error_message = "firewall_sku_tier must be Standard or Premium."
  }
}

variable "availability_zones" {
  description = "Availability zones for the firewall and its public IP."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "spoke_address_spaces" {
  description = "Spoke address ranges that may use the firewall for outbound traffic."
  type        = list(string)
}

variable "private_dns_zones" {
  description = "Private DNS zones hosted in the hub and linked to the hub network. Spokes resolve them through the firewall DNS proxy."
  type        = set(string)
  default = [
    "privatelink.blob.core.windows.net",
    "privatelink.vaultcore.azure.net",
    "privatelink.azurecr.io",
  ]
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace that receives firewall logs."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
