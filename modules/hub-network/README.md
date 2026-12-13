# hub-network

Hub of a hub-and-spoke network: Azure Firewall for all spoke egress and DNS, and the shared private DNS zones.

## What it creates

- Hub virtual network with AzureFirewallSubnet and an optional GatewaySubnet
- Zone-redundant Azure Firewall with a firewall policy: threat intelligence Deny, DNS proxy, IDPS Deny on Premium
- Rule collection group with the egress AKS needs (FQDN tag, NTP, tunnel ports)
- Firewall diagnostics to Log Analytics
- Private DNS zones linked to the hub

## Usage

```hcl
module "hub_network" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/hub-network?ref=v2.0.0"

  name_suffix          = "hub-prod-cin-001"
  location             = "centralindia"
  resource_group_name  = "rg-hub-prod-cin-001"
  address_space        = ["10.0.0.0/22"]
  spoke_address_spaces = ["10.10.0.0/16"]

  subnet_prefixes = {
    firewall = "10.0.0.0/26"
  }

  log_analytics_workspace_id = "<workspace ID>"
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
| `name_suffix` | Name suffix from the naming module, for example hub-prod-cin-001. | `string` | n/a | yes |
| `location` | Azure region for the hub. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group for the hub resources. | `string` | n/a | yes |
| `address_space` | Address space of the hub virtual network. | `list(string)` | n/a | yes |
| `subnet_prefixes` | Address prefixes for the hub subnets. | `object` | n/a | yes |
| `firewall_sku_tier` | Azure Firewall tier. Premium adds IDPS and TLS inspection. | `string` | `"Premium"` | no |
| `availability_zones` | Availability zones for the firewall and its public IP. | `list(string)` | `["1", "2", "3"]` | no |
| `spoke_address_spaces` | Spoke address ranges that may use the firewall for outbound traffic. | `list(string)` | n/a | yes |
| `private_dns_zones` | Private DNS zones hosted in the hub and linked to the hub network. Spokes resolve them through the firewall DNS proxy. | `set(string)` | see variables.tf | no |
| `log_analytics_workspace_id` | Log Analytics workspace that receives firewall logs. | `string` | n/a | yes |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `virtual_network_id` | ID of the hub virtual network. |
| `virtual_network_name` | Name of the hub virtual network. |
| `firewall_private_ip` | Private IP of Azure Firewall. Spokes use it as next hop and DNS server. |
| `firewall_policy_id` | ID of the firewall policy, so workload teams can add their own rule collection groups. |
| `private_dns_zone_ids` | Map of private DNS zone name to zone ID. |
<!-- END_TF_DOCS -->
