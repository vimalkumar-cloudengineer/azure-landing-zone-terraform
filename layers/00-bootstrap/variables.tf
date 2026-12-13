variable "subscription_id" {
  description = "Management subscription that holds the Terraform state."
  type        = string
}

variable "location" {
  description = "Azure region for the state storage."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
  default     = "prod"
}

variable "state_containers" {
  description = "One blob container per layer keeps state files and access separated."
  type        = set(string)
  default     = ["management", "connectivity", "workloads"]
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

variable "state_contributor_principal_ids" {
  description = "Object IDs of the pipeline identities that read and write state, keyed by a friendly name."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
