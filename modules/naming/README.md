# naming

Builds consistent resource names in the Cloud Adoption Framework style: `<type>-<workload>-<environment>-<region>-<instance>`. Pure Terraform, no provider and no resources.

## What it creates

- Nothing in Azure. It returns a map of names for the common resource types, with length and character limits applied (Key Vault, storage account, container registry).

## Usage

```hcl
module "naming" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/naming?ref=v2.0.0"

  workload    = "app"
  environment = "prod"
  location    = "centralindia"
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `workload` | Short workload or platform name, lowercase letters and digits only (for example: platform, hub, aks). | `string` | n/a | yes |
| `environment` | Deployment environment. | `string` | n/a | yes |
| `location` | Azure region name, for example centralindia. | `string` | n/a | yes |
| `instance` | Instance number, used when the same workload is deployed more than once in a region. | `string` | `"001"` | no |

## Outputs

| Name | Description |
|---|---|
| `suffix` | Shared name suffix: <workload>-<environment>-<region>-<instance>. |
| `region_short` | Short region code used in names. |
| `names` | Resource names for the common resource types. |
<!-- END_TF_DOCS -->
