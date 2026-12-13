# aks-cluster

Private AKS cluster for a landing zone: Entra ID only, Azure CNI Overlay with Cilium, egress through the hub firewall.

## What it creates

- User-assigned control plane identity with Network Contributor on the VNet and route table and Private DNS Zone Contributor on the API server zone
- Private cluster with no public FQDN, local accounts disabled, Azure RBAC, workload identity and OIDC issuer
- System pool for critical add-ons only, across zones, ephemeral OS disks, encryption at host
- Autoscaling user node pools
- Automatic patch and node image upgrades, Azure Policy, image cleaner, Secrets Store CSI with rotation, Container Insights, Defender for Containers

## Usage

```hcl
module "aks" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/aks-cluster?ref=v2.0.0"

  name                       = "aks-app-prod-cin-001"
  location                   = "centralindia"
  resource_group_name        = "rg-aks-prod-cin-001"
  node_subnet_id             = "<subnet ID>"
  virtual_network_id         = "<spoke VNet ID>"
  route_table_id             = "<route table ID>"
  private_dns_zone_id        = "<privatelink.<region>.azmk8s.io zone ID>"
  admin_group_object_ids     = ["<Entra ID group object ID>"]
  log_analytics_workspace_id = "<workspace ID>"
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

## Notes

- Encryption at host needs the `EncryptionAtHost` feature registered on the subscription.
- Pod and service ranges must not overlap any routed network.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |
| azurerm | >= 4.14, < 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `name` | Name of the AKS cluster. | `string` | n/a | yes |
| `location` | Azure region for the cluster. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group for the cluster. | `string` | n/a | yes |
| `kubernetes_version` | Kubernetes minor version, for example 1.31. Null uses the current AKS default. | `string` | `null` | no |
| `sku_tier` | AKS control plane tier. Standard includes the uptime SLA. | `string` | `"Standard"` | no |
| `node_subnet_id` | Subnet for the node pools. | `string` | n/a | yes |
| `virtual_network_id` | Spoke virtual network. The cluster identity gets Network Contributor on it. | `string` | n/a | yes |
| `route_table_id` | Route table attached to the node subnet. Needed for user-defined routing outbound. | `string` | n/a | yes |
| `private_dns_zone_id` | Private DNS zone for the API server, for example privatelink.centralindia.azmk8s.io, hosted in the hub. | `string` | n/a | yes |
| `admin_group_object_ids` | Entra ID groups that get cluster admin through Azure RBAC. | `list(string)` | n/a | yes |
| `log_analytics_workspace_id` | Workspace for Container Insights and Defender for Containers. | `string` | n/a | yes |
| `network` | Overlay pod and service ranges. They must not overlap any routed network. | `object` | see variables.tf | no |
| `system_node_pool` | Size of the system node pool. It only runs critical add-ons. | `object` | `{}` | no |
| `user_node_pools` | Additional user node pools for workloads, keyed by pool name (max 12 characters). | `map(object)` | `{"apps": {}}` | no |
| `availability_zones` | Availability zones for the node pools. | `list(string)` | `["1", "2", "3"]` | no |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `id` | ID of the AKS cluster. |
| `name` | Name of the AKS cluster. |
| `oidc_issuer_url` | OIDC issuer URL, used for workload identity federation. |
| `kubelet_object_id` | Object ID of the kubelet identity, for registry pull rights. |
| `node_resource_group` | Resource group AKS manages for the node resources. |
<!-- END_TF_DOCS -->
