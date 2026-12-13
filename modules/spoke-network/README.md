# spoke-network

Spoke virtual network peered to the hub, with all outbound traffic and DNS going through the hub firewall.

## What it creates

- Spoke virtual network using the firewall as DNS server
- Subnets, each with its own NSG, optional delegation and private endpoint policy
- Route table sending 0.0.0.0/0 to the firewall, attached to routed subnets
- Peering in both directions; the hub side uses the `azurerm.hub` provider in the connectivity subscription

## Usage

```hcl
module "spoke" {
  source = "git::https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform.git//modules/spoke-network?ref=v2.0.0"

  providers = {
    azurerm     = azurerm
    azurerm.hub = azurerm.connectivity
  }

  name_suffix            = "app-prod-cin-001"
  location               = "centralindia"
  resource_group_name    = "rg-app-prod-cin-001"
  address_space          = ["10.10.0.0/16"]
  hub_virtual_network_id = "<hub VNet ID>"
  firewall_private_ip    = "10.0.0.4"

  subnets = {
    app = { address_prefix = "10.10.0.0/24" }
  }
}
```

A complete, validated example is in [`examples/basic`](examples/basic).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.9.0 |
| azurerm | >= 4.14, < 5.0 (default and `azurerm.hub` alias) |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|:---:|
| `name_suffix` | Name suffix from the naming module, for example aks-prod-cin-001. | `string` | n/a | yes |
| `location` | Azure region for the spoke. | `string` | n/a | yes |
| `resource_group_name` | Existing resource group for the spoke network. | `string` | n/a | yes |
| `address_space` | Address space of the spoke virtual network. | `list(string)` | n/a | yes |
| `subnets` | Subnets to create. Every subnet gets its own NSG. Set route_to_firewall to send 0.0.0.0/0 through the hub firewall, and delegation for services that need one, such as Application Gateway for Containers. | `map(object)` | n/a | yes |
| `hub_virtual_network_id` | ID of the hub virtual network to peer with. | `string` | n/a | yes |
| `firewall_private_ip` | Private IP of the hub firewall, used as next hop and as DNS server. | `string` | n/a | yes |
| `tags` | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `virtual_network_id` | ID of the spoke virtual network. |
| `subnet_ids` | Map of subnet key to subnet ID. |
| `route_table_id` | ID of the route table that sends outbound traffic through the firewall. |
<!-- END_TF_DOCS -->
