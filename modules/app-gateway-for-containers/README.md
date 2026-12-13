# app-gateway-for-containers

Azure side of Application Gateway for Containers for AKS ingress through the Gateway API.

## What it creates

- Application Gateway for Containers associated with a delegated subnet
- Frontends
- User-assigned identity for the ALB Controller, federated with the cluster OIDC issuer
- AppGw for Containers Configuration Manager on the gateway and Network Contributor on the subnet

## Usage

```hcl
module "ingress" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/app-gateway-for-containers?ref=v2.0.0"

  name                = "agc-app-prod-cin-001"
  resource_group_name = "rg-aks-prod-cin-001"
  location            = "centralindia"
  subnet_id           = "<delegated subnet ID>"
  oidc_issuer_url     = "<AKS OIDC issuer URL>"
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

## Notes

- The ALB Controller runs in the cluster and is installed separately. Annotate its service account with `controller_client_id`.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |
| azurerm | >= 4.14, < 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `name` | Name of Application Gateway for Containers. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `subnet_id` | Subnet delegated to Microsoft.ServiceNetworking/trafficControllers, at least /24. | `string` | n/a | yes |
| `frontends` | Frontend names to create. | `set(string)` | `["default"]` | no |
| `oidc_issuer_url` | OIDC issuer URL of the AKS cluster that runs the ALB Controller. | `string` | n/a | yes |
| `controller_service_account` | Namespace and service account of the ALB Controller in the cluster. | `object` | see variables.tf | no |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `id` | ID of Application Gateway for Containers, referenced from Gateway API resources. |
| `frontend_fqdns` | Map of frontend name to its generated FQDN. |
| `controller_client_id` | Client ID for the ALB Controller service account annotation. |
<!-- END_TF_DOCS -->
