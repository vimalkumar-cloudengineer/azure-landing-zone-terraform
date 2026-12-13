variable "management_subscription_id" {
  description = "Subscription for shared management resources such as Log Analytics."
  type        = string
}

variable "location" {
  description = "Primary Azure region."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
  default     = "prod"
}

variable "root_management_group" {
  description = "Top-level management group created under the tenant root group."
  type = object({
    name         = string
    display_name = string
  })
}

variable "subscription_placement" {
  description = "Subscriptions to move into the hierarchy, keyed by a friendly name. management_group is root or one of: platform, landing-zones, management, connectivity, identity, corp, online, sandbox, decommissioned."
  type = map(object({
    subscription_id  = string
    management_group = string
  }))
  default = {}
}

variable "allowed_locations" {
  description = "Regions allowed by policy."
  type        = list(string)
}

variable "policy_enforce" {
  description = "Set false to run the baseline in audit-only mode while you review compliance."
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Retention for the central Log Analytics workspace."
  type        = number
  default     = 90
}

variable "alert_email_receivers" {
  description = "Email receivers for the platform action group, keyed by a friendly name."
  type        = map(string)
  default     = {}
}

variable "pim_eligibility_days" {
  description = "How long the PIM eligible Owner assignment for platform admins lasts before it must be renewed."
  type        = number
  default     = 365
}

variable "conditional_access_state" {
  description = "State of the MFA policy for privileged groups: enabledForReportingButNotEnforced or enabled."
  type        = string
  default     = "enabledForReportingButNotEnforced"

  validation {
    condition     = contains(["enabled", "enabledForReportingButNotEnforced", "disabled"], var.conditional_access_state)
    error_message = "conditional_access_state must be enabled, enabledForReportingButNotEnforced or disabled."
  }
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
