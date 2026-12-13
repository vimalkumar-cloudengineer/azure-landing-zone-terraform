# identity-rbac

Zero Trust access model: group-based RBAC, write roles only through Privileged Identity Management, and MFA for privileged groups.

## What it creates

- Entra ID security groups
- Standing role assignments (keep these read-only)
- PIM eligible role assignments, time-bound
- A Conditional Access policy that requires MFA for privileged groups, report-only by default

## Usage

```hcl
module "identity_rbac" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/identity-rbac?ref=v2.0.0"

  group_name_prefix = "grp-alz"
  scope_id          = "<management group ID>"

  groups = {
    platform-admins = {
      description    = "Platform administrators"
      standing_roles = ["Reader"]
      eligible_roles = ["Owner"]
      privileged     = true
    }
  }
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

## Notes

- PIM and Conditional Access need Entra ID P2 and P1 licences.
- Check the report-only policy in the sign-in logs before setting `conditional_access_state = "enabled"`.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |
| azurerm | >= 4.14, < 5.0 |
| azuread | >= 3.0, < 4.0 |
| time | >= 0.12, < 1.0 |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `group_name_prefix` | Prefix for the Entra ID group names, for example grp-alz. | `string` | n/a | yes |
| `groups` | Security groups keyed by short name. For each group: - standing_roles: built-in role names assigned permanently at scope_id (keep these to read-only roles). - eligible_roles: built-in role names the group can activate through PIM at scope_id. - privileged: include the group in the MFA Conditional Access policy. | `map(object)` | n/a | yes |
| `scope_id` | Scope for the role assignments, usually the top-level management group ID. | `string` | n/a | yes |
| `pim_eligibility_days` | How long PIM eligible assignments last before they must be renewed. | `number` | `365` | no |
| `conditional_access_state` | State of the MFA policy for privileged groups: enabledForReportingButNotEnforced, enabled or disabled. | `string` | `"enabledForReportingButNotEnforced"` | no |

## Outputs

| Name | Description |
|---|---|
| `group_object_ids` | Map of group key to Entra ID object ID. |
| `conditional_access_policy_id` | ID of the MFA policy, or null when no group is privileged. |
<!-- END_TF_DOCS -->
