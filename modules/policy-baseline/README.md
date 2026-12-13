# policy-baseline

A security baseline initiative assigned at a management group, so every landing zone below it inherits the same guardrails.

## What it creates

- Custom policy: subnets must have an NSG (Azure platform subnets excluded)
- Initiative with built-in policies: allowed locations, required resource group tags, secure transfer for storage, no public IPs on NICs, no privileged containers in AKS
- Assignment with a non-compliance message

## Usage

```hcl
module "policy_baseline" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/policy-baseline?ref=v2.0.0"

  definition_management_group_id = "<top-level management group ID>"
  assignment_management_group_id = "<management group ID>"
  allowed_locations              = ["centralindia", "southindia"]
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

## Notes

- Set `enforce = false` to roll out in audit-only mode and review compliance before deny effects apply.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |
| azurerm | >= 4.14, < 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `definition_management_group_id` | Management group where the custom policy definitions and the initiative are stored. Usually the top-level landing zone management group. | `string` | n/a | yes |
| `assignment_management_group_id` | Management group the initiative is assigned to. Everything below it inherits the baseline. | `string` | n/a | yes |
| `allowed_locations` | Azure regions where resources may be created. | `list(string)` | n/a | yes |
| `required_resource_group_tags` | Tag names every resource group must carry. | `list(string)` | `["owner", "cost-center", "environment"]` | no |
| `enforce` | When false the assignment runs in DoNotEnforce mode, so you can review compliance before turning on deny effects. | `bool` | `true` | no |

## Outputs

| Name | Description |
|---|---|
| `initiative_id` | ID of the security baseline initiative. |
| `assignment_id` | ID of the initiative assignment. |
<!-- END_TF_DOCS -->
