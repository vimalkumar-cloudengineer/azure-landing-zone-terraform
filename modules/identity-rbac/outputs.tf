output "group_object_ids" {
  description = "Map of group key to Entra ID object ID."
  value       = { for key, group in azuread_group.this : key => group.object_id }
}

output "conditional_access_policy_id" {
  description = "ID of the MFA policy, or null when no group is privileged."
  value       = one(azuread_conditional_access_policy.privileged_mfa[*].id)
}
