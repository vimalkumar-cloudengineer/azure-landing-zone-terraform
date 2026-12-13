# state-backend

Storage for Terraform remote state that pipelines reach with Entra ID only.

## What it creates

- Resource group with a CanNotDelete lock
- StorageV2 account: GZRS, TLS 1.2, infrastructure encryption, no shared keys, no public blobs, storage firewall
- Blob versioning, change feed and soft delete for blobs and containers
- One private container per layer
- Storage Blob Data Contributor for each pipeline identity

## Usage

```hcl
module "state_backend" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/state-backend?ref=v2.0.0"

  resource_group_name  = "rg-tfstate-prod-cin-001"
  storage_account_name = "sttfstateprodcin001"
  location             = "centralindia"

  contributor_principal_ids = {
    pipeline = "<pipeline identity object ID>"
  }
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

## Notes

- Use `use_azuread_auth = true` in the backend config, because shared keys are disabled.
- Run the first apply with local state, then migrate into the new account.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |
| azurerm | >= 4.14, < 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `resource_group_name` | Name of the resource group created for the state storage. | `string` | n/a | yes |
| `storage_account_name` | Globally unique storage account name, 3-24 lowercase letters and digits. | `string` | n/a | yes |
| `location` | Azure region for the state storage. | `string` | n/a | yes |
| `containers` | Blob containers to create. One per layer keeps state files and access separated. | `set(string)` | `["management", "connectivity", "workloads"]` | no |
| `replication_type` | Storage replication. GZRS keeps state zone and geo redundant. | `string` | `"GZRS"` | no |
| `public_network_access_enabled` | Keep false when pipelines run on self-hosted agents inside the platform network. Set true only for the first apply from a workstation, together with allowed_ip_ranges. | `bool` | `false` | no |
| `allowed_ip_ranges` | Public IP ranges allowed through the storage firewall when public access is on. | `list(string)` | `[]` | no |
| `blob_retention_days` | Soft delete retention for blobs and containers. | `number` | `30` | no |
| `contributor_principal_ids` | Pipeline identities that read and write state, keyed by a friendly name. | `map(string)` | `{}` | no |
| `lock_enabled` | Add a CanNotDelete lock on the resource group. | `bool` | `true` | no |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `resource_group_name` | Resource group that holds the state storage account. |
| `storage_account_id` | ID of the state storage account. |
| `storage_account_name` | Name of the state storage account. |
| `containers` | Names of the state containers. |
<!-- END_TF_DOCS -->
