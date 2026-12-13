# container-registry

Private Premium container registry reached only through a private endpoint, with identity-based pull and push.

## What it creates

- Premium registry: admin user off, anonymous pull off, public access off, zone redundant, dedicated data endpoints, quarantine, content trust, retention for untagged manifests
- Private endpoint in the hub DNS zone
- AcrPull and AcrPush role assignments

## Usage

```hcl
module "container_registry" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/container-registry?ref=v2.0.0"

  name                = "crappprodcin001"
  resource_group_name = "rg-app-prod-cin-001"
  location            = "centralindia"

  private_endpoint = {
    subnet_id           = "<private endpoint subnet ID>"
    private_dns_zone_id = "<privatelink.azurecr.io zone ID>"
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
| `name` | Globally unique registry name, 5-50 letters and digits. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group for the registry. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `private_endpoint` | Subnet and private DNS zone (privatelink.azurecr.io) for the registry private endpoint. | `object` | n/a | yes |
| `pull_principal_ids` | Identities that get AcrPull, keyed by a friendly name (for example an AKS kubelet identity). | `map(string)` | `{}` | no |
| `push_principal_ids` | Identities that get AcrPush, keyed by a friendly name (for example a build pipeline). | `map(string)` | `{}` | no |
| `retention_days` | Days to keep untagged manifests. | `number` | `7` | no |
| `zone_redundancy_enabled` | Spread the registry across availability zones. | `bool` | `true` | no |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `id` | ID of the container registry. |
| `login_server` | Login server of the registry. |
<!-- END_TF_DOCS -->
