variable "name" {
  description = "Globally unique Key Vault name, 3-24 characters."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "name must be 3-24 letters, digits or hyphens, starting with a letter."
  }
}

variable "resource_group_name" {
  description = "Existing resource group for the vault."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "tenant_id" {
  description = "Entra ID tenant ID."
  type        = string
}

variable "sku_name" {
  description = "standard or premium (HSM-backed keys)."
  type        = string
  default     = "premium"
}

variable "soft_delete_retention_days" {
  description = "Days a deleted vault or object can be recovered."
  type        = number
  default     = 90
}

variable "private_endpoint" {
  description = "Subnet and private DNS zone (privatelink.vaultcore.azure.net) for the vault private endpoint."
  type = object({
    subnet_id           = string
    private_dns_zone_id = string
  })
}

variable "log_analytics_workspace_id" {
  description = "Workspace that receives audit logs. Null skips the diagnostic setting."
  type        = string
  default     = null
}

variable "role_assignments" {
  description = "Data plane roles, keyed by a friendly name. role is a built-in role such as Key Vault Secrets User."
  type = map(object({
    principal_id = string
    role         = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
