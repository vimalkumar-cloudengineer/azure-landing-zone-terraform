variable "group_name_prefix" {
  description = "Prefix for the Entra ID group names, for example grp-alz."
  type        = string
}

variable "groups" {
  description = <<-EOT
    Security groups keyed by short name. For each group:
    - standing_roles: built-in role names assigned permanently at scope_id (keep these to read-only roles).
    - eligible_roles: built-in role names the group can activate through PIM at scope_id.
    - privileged: include the group in the MFA Conditional Access policy.
  EOT
  type = map(object({
    description    = string
    standing_roles = optional(list(string), [])
    eligible_roles = optional(list(string), [])
    privileged     = optional(bool, false)
  }))
}

variable "scope_id" {
  description = "Scope for the role assignments, usually the top-level management group ID."
  type        = string
}

variable "pim_eligibility_days" {
  description = "How long PIM eligible assignments last before they must be renewed."
  type        = number
  default     = 365
}

variable "conditional_access_state" {
  description = "State of the MFA policy for privileged groups: enabledForReportingButNotEnforced, enabled or disabled."
  type        = string
  default     = "enabledForReportingButNotEnforced"

  validation {
    condition     = contains(["enabled", "enabledForReportingButNotEnforced", "disabled"], var.conditional_access_state)
    error_message = "conditional_access_state must be enabled, enabledForReportingButNotEnforced or disabled."
  }
}
