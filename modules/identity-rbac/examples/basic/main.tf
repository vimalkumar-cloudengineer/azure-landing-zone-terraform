# Operators read by default and activate Contributor through PIM when needed.
module "identity_rbac" {
  source = "../.."

  group_name_prefix = "grp-app"
  scope_id          = "/subscriptions/00000000-0000-0000-0000-000000000000"

  groups = {
    operators = {
      description    = "Application operators"
      standing_roles = ["Reader"]
      eligible_roles = ["Contributor"]
      privileged     = true
    }
    auditors = {
      description    = "Security auditors"
      standing_roles = ["Security Reader"]
    }
  }
}

output "group_object_ids" {
  description = "Object IDs of the created groups."
  value       = module.identity_rbac.group_object_ids
}
