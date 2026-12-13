# monitoring

Central Log Analytics workspace for platform logs, with an optional action group for alerts.

## What it creates

- Log Analytics workspace (PerGB2018) with retention and optional daily cap
- Action group with email receivers, when any are given

## Usage

```hcl
module "monitoring" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/monitoring?ref=v2.0.0"

  name                = "log-mgmt-prod-cin-001"
  resource_group_name = "rg-mgmt-prod-cin-001"
  location            = "centralindia"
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
| `name` | Name of the Log Analytics workspace. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group for the monitoring resources. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `retention_in_days` | Interactive retention for the workspace. | `number` | `90` | no |
| `daily_quota_gb` | Daily ingestion cap in GB. -1 means no cap. | `number` | `-1` | no |
| `alert_email_receivers` | Email receivers for the platform action group, keyed by a friendly name. Leave empty to skip the action group. | `map(string)` | `{}` | no |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `workspace_id` | Resource ID of the Log Analytics workspace. |
| `workspace_customer_id` | Workspace (customer) ID used by agents. |
| `action_group_id` | ID of the platform action group, or null when no receivers are set. |
<!-- END_TF_DOCS -->
