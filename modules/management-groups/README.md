# management-groups

Management group hierarchy based on the Azure landing zone reference architecture, plus subscription placement.

## What it creates

- A top-level management group
- Two levels of child groups (defaults: platform, landing-zones, sandbox, decommissioned, and management, connectivity, identity, corp, online)
- Subscription associations

## Usage

```hcl
module "management_groups" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/management-groups?ref=v2.0.0"

  root = {
    name         = "alz"
    display_name = "Azure landing zones"
  }

  subscription_placement = {
    connectivity = {
      subscription_id  = "<subscription ID>"
      management_group = "connectivity"
    }
  }
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |
| azurerm | >= 4.14, < 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `root` | Top-level management group. Its name is also the prefix for every child name. | `object` | n/a | yes |
| `parent_management_group_id` | Parent of the top-level group. Null places it under the tenant root group. | `string` | `null` | no |
| `children` | Child management groups keyed by short name. parent is another key in this map, or null for a direct child of the root. Nesting is limited to two levels below the root. | `map(object)` | see variables.tf | no |
| `subscription_placement` | Subscriptions to move into the hierarchy, keyed by a friendly name. management_group is a key in children, or \"root\". | `map(object)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `root_id` | ID of the top-level management group. |
| `ids` | Map of management group key (including root) to ID. |
<!-- END_TF_DOCS -->
