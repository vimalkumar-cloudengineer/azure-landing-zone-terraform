variable "root" {
  description = "Top-level management group. Its name is also the prefix for every child name."
  type = object({
    name         = string
    display_name = string
  })
}

variable "parent_management_group_id" {
  description = "Parent of the top-level group. Null places it under the tenant root group."
  type        = string
  default     = null
}

variable "children" {
  description = "Child management groups keyed by short name. parent is another key in this map, or null for a direct child of the root. Nesting is limited to two levels below the root."
  type = map(object({
    display_name = string
    parent       = optional(string)
  }))
  default = {
    platform       = { display_name = "Platform" }
    landing-zones  = { display_name = "Landing zones" }
    sandbox        = { display_name = "Sandbox" }
    decommissioned = { display_name = "Decommissioned" }
    management     = { display_name = "Management", parent = "platform" }
    connectivity   = { display_name = "Connectivity", parent = "platform" }
    identity       = { display_name = "Identity", parent = "platform" }
    corp           = { display_name = "Corp", parent = "landing-zones" }
    online         = { display_name = "Online", parent = "landing-zones" }
  }

  validation {
    condition = alltrue([
      for child in values(var.children) : child.parent == null || contains(keys(var.children), coalesce(child.parent, "-"))
    ])
    error_message = "Every parent must be another key in children, or null."
  }
}

variable "subscription_placement" {
  description = "Subscriptions to move into the hierarchy, keyed by a friendly name. management_group is a key in children, or \"root\"."
  type = map(object({
    subscription_id  = string
    management_group = string
  }))
  default = {}
}
