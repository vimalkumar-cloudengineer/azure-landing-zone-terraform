variable "name" {
  description = "Globally unique registry name, 5-50 letters and digits."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.name))
    error_message = "name must be 5-50 letters or digits."
  }
}

variable "resource_group_name" {
  description = "Existing resource group for the registry."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "private_endpoint" {
  description = "Subnet and private DNS zone (privatelink.azurecr.io) for the registry private endpoint."
  type = object({
    subnet_id           = string
    private_dns_zone_id = string
  })
}

variable "pull_principal_ids" {
  description = "Identities that get AcrPull, keyed by a friendly name (for example an AKS kubelet identity)."
  type        = map(string)
  default     = {}
}

variable "push_principal_ids" {
  description = "Identities that get AcrPush, keyed by a friendly name (for example a build pipeline)."
  type        = map(string)
  default     = {}
}

variable "retention_days" {
  description = "Days to keep untagged manifests."
  type        = number
  default     = 7
}

variable "zone_redundancy_enabled" {
  description = "Spread the registry across availability zones."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
