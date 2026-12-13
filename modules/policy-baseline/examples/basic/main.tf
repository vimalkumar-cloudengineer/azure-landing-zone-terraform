# Audit-only rollout: review compliance first, then set enforce = true.
module "policy_baseline" {
  source = "../.."

  definition_management_group_id = "/providers/Microsoft.Management/managementGroups/alz"
  assignment_management_group_id = "/providers/Microsoft.Management/managementGroups/alz-landing-zones"
  allowed_locations              = ["centralindia", "southindia"]
  required_resource_group_tags   = ["owner", "cost-center"]
  enforce                        = false
}
