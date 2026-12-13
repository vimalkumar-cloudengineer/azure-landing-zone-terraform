variable "resource_group_name" {
  description = "Name of the resource group created for the state storage."
  type        = string
}

variable "storage_account_name" {
  description = "Globally unique storage account name, 3-24 lowercase letters and digits."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must be 3-24 lowercase letters or digits."
  }
}

variable "location" {
  description = "Azure region for the state storage."
  type        = string
}

variable "containers" {
  description = "Blob containers to create. One per layer keeps state files and access separated."
  type        = set(string)
  default     = ["management", "connectivity", "workloads"]
}

variable "replication_type" {
  description = "Storage replication. GZRS keeps state zone and geo redundant."
  type        = string
  default     = "GZRS"
}

variable "public_network_access_enabled" {
  description = "Keep false when pipelines run on self-hosted agents inside the platform network. Set true only for the first apply from a workstation, together with allowed_ip_ranges."
  type        = bool
  default     = false
}

variable "allowed_ip_ranges" {
  description = "Public IP ranges allowed through the storage firewall when public access is on."
  type        = list(string)
  default     = []
}

variable "blob_retention_days" {
  description = "Soft delete retention for blobs and containers."
  type        = number
  default     = 30
}

variable "contributor_principal_ids" {
  description = "Pipeline identities that read and write state, keyed by a friendly name."
  type        = map(string)
  default     = {}
}

variable "lock_enabled" {
  description = "Add a CanNotDelete lock on the resource group."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
