variable "definition_management_group_id" {
  description = "Management group where the custom policy definitions and the initiative are stored. Usually the top-level landing zone management group."
  type        = string
}

variable "assignment_management_group_id" {
  description = "Management group the initiative is assigned to. Everything below it inherits the baseline."
  type        = string
}

variable "allowed_locations" {
  description = "Azure regions where resources may be created."
  type        = list(string)

  validation {
    condition     = length(var.allowed_locations) > 0
    error_message = "Provide at least one allowed location."
  }
}

variable "required_resource_group_tags" {
  description = "Tag names every resource group must carry."
  type        = list(string)
  default     = ["owner", "cost-center", "environment"]
}

variable "enforce" {
  description = "When false the assignment runs in DoNotEnforce mode, so you can review compliance before turning on deny effects."
  type        = bool
  default     = true
}
