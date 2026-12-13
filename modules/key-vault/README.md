# key-vault

Private Key Vault with Azure RBAC, purge protection and audit logging.

## What it creates

- Key Vault with RBAC authorization, purge protection, soft delete, public access off and a deny-by-default firewall
- Private endpoint in the hub DNS zone
- Audit logs to Log Analytics (optional)
- Data plane role assignments

## Usage

```hcl
module "key_vault" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/key-vault?ref=v2.0.0"

  name                = "kv-app-prod-cin-001"
  resource_group_name = "rg-app-prod-cin-001"
  location            = "centralindia"
  tenant_id           = "<tenant ID>"

  private_endpoint = {
    subnet_id           = "<private endpoint subnet ID>"
    private_dns_zone_id = "<privatelink.vaultcore.azure.net zone ID>"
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
| `name` | Globally unique Key Vault name, 3-24 characters. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group for the vault. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `tenant_id` | Entra ID tenant ID. | `string` | n/a | yes |
| `sku_name` | standard or premium (HSM-backed keys). | `string` | `"premium"` | no |
| `soft_delete_retention_days` | Days a deleted vault or object can be recovered. | `number` | `90` | no |
| `private_endpoint` | Subnet and private DNS zone (privatelink.vaultcore.azure.net) for the vault private endpoint. | `object` | n/a | yes |
| `log_analytics_workspace_id` | Workspace that receives audit logs. Null skips the diagnostic setting. | `string` | `null` | no |
| `role_assignments` | Data plane roles, keyed by a friendly name. role is a built-in role such as Key Vault Secrets User. | `map(object)` | `{}` | no |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `id` | ID of the Key Vault. |
| `vault_uri` | URI of the Key Vault. |
<!-- END_TF_DOCS -->
