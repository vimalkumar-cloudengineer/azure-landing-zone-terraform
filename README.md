# Azure landing zone in Terraform

[![ci](https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform/actions/workflows/ci.yml/badge.svg)](https://github.com/vimalkumar-cloudengineer/azure-landing-zone-terraform/actions/workflows/ci.yml)
![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.9-844FBA?logo=terraform&logoColor=white)
![AzureRM](https://img.shields.io/badge/azurerm-4.x-0078D4?logo=microsoftazure&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)

A reference implementation of an enterprise Azure landing zone, built in layers with Terraform: governance and policy, Zero Trust access, hub-and-spoke networking through Azure Firewall, and a private AKS platform with Cilium and Application Gateway for Containers. It is built from a library of twelve reusable modules, each with its own README and example. Every change is checked by CI with `terraform fmt`, `terraform validate`, tflint, Checkov and Trivy.

It is a generic showcase of how I structure this kind of platform. All names, IDs and address ranges are example values.

## Architecture

```mermaid
flowchart TB
    subgraph Tenant["Entra ID tenant"]
        direction TB
        Groups["Privileged groups<br/>PIM eligible Owner<br/>Conditional Access MFA"]
        subgraph MG["Management groups"]
            Root["alz (security baseline initiative)"]
            Root --> Platform["platform"]
            Root --> LZ["landing-zones"]
            Root --> Sandbox["sandbox"]
            Root --> Decom["decommissioned"]
            Platform --> Mgmt["management"]
            Platform --> Conn["connectivity"]
            Platform --> Ident["identity"]
            LZ --> Corp["corp"]
            LZ --> Online["online"]
        end
    end

    subgraph ConnSub["Connectivity subscription"]
        subgraph Hub["Hub VNet 10.0.0.0/22"]
            FW["Azure Firewall Premium<br/>IDPS, threat intel deny,<br/>DNS proxy"]
            DNS["Private DNS zones<br/>azmk8s, acr, vault, blob"]
        end
    end

    subgraph WorkSub["AKS platform subscription (corp)"]
        subgraph Spoke["Spoke VNet 10.10.0.0/16"]
            AKS["Private AKS<br/>CNI Overlay + Cilium<br/>Entra ID RBAC, workload identity"]
            AGC["Application Gateway<br/>for Containers"]
            PE["Private endpoints"]
        end
        ACR["Container registry<br/>(Premium, private)"]
        KV["Key Vault<br/>(RBAC, private)"]
    end

    subgraph MgmtSub["Management subscription"]
        LAW["Log Analytics"]
        State["Terraform state<br/>(GZRS, Entra ID auth only)"]
    end

    Spoke <-->|peering| Hub
    AKS -- "0.0.0.0/0 via UDR" --> FW
    PE --> ACR
    PE --> KV
    Users(("Users")) --> AGC --> AKS
    FW -. logs .-> LAW
    AKS -. Container Insights, Defender .-> LAW
```

## How it is organised

The repository has two parts:

- **`modules/`**: a library of twelve reusable, single-purpose modules. Each has its own variables, outputs, README and a validated example, so it can be used on its own in any Azure estate.
- **`layers/`**: root compositions that wire the modules together into a landing zone. Each layer has separate state, its own pipeline identity and a small blast radius. Layers are applied in order and outputs of one layer are passed to the next as variables.

### Module library

| Module | Purpose |
|---|---|
| [`naming`](modules/naming) | CAF-style names with length and character limits |
| [`state-backend`](modules/state-backend) | Terraform state storage reached with Entra ID only |
| [`management-groups`](modules/management-groups) | Landing zone management group hierarchy and subscription placement |
| [`policy-baseline`](modules/policy-baseline) | Custom policy, security initiative and assignment |
| [`identity-rbac`](modules/identity-rbac) | Entra ID groups, standing read roles, PIM eligible roles, Conditional Access MFA |
| [`monitoring`](modules/monitoring) | Central Log Analytics workspace and action group |
| [`hub-network`](modules/hub-network) | Hub VNet, Azure Firewall and policy, private DNS zones |
| [`spoke-network`](modules/spoke-network) | Spoke VNet, NSG per subnet, UDR to the firewall, two-way peering |
| [`aks-cluster`](modules/aks-cluster) | Private AKS with CNI Overlay, Cilium and Entra ID RBAC |
| [`container-registry`](modules/container-registry) | Private Premium registry with identity-based pull and push |
| [`key-vault`](modules/key-vault) | Private Key Vault with RBAC, purge protection and audit logs |
| [`app-gateway-for-containers`](modules/app-gateway-for-containers) | Ingress gateway and the ALB Controller's federated identity |

### Layers

| Layer | Modules it composes | Scope |
|---|---|---|
| [`00-bootstrap`](layers/00-bootstrap) | naming, state-backend | Management subscription |
| [`10-management`](layers/10-management) | naming, management-groups, policy-baseline, monitoring, identity-rbac | Tenant and management subscription |
| [`20-connectivity`](layers/20-connectivity) | naming, hub-network | Connectivity subscription |
| [`30-aks-platform`](layers/30-aks-platform) | naming, spoke-network, aks-cluster, container-registry, key-vault, app-gateway-for-containers | Workload subscription |

## Repository structure

```text
.
├── .github/workflows/ci.yml        # fmt, validate, tflint, Checkov, Trivy
├── .tflint.hcl
├── layers/                         # Root compositions, one state file each
│   ├── 00-bootstrap/
│   ├── 10-management/
│   ├── 20-connectivity/
│   └── 30-aks-platform/
└── modules/
    └── <module>/
        ├── main.tf
        ├── variables.tf            # typed, described, validated inputs
        ├── outputs.tf
        ├── versions.tf             # provider version constraints
        ├── README.md               # usage, inputs and outputs
        └── examples/basic/         # validated in CI
```

Each layer has `terraform.tfvars.example`, `backend.hcl.example` and a `moved.tf` that keeps deployments made before the module refactor in place. Real `*.tfvars` and `backend.hcl` files are ignored by Git.

## Using a module on its own

Reference a module by Git tag, so upgrades are deliberate:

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

Module conventions:

- One purpose per module, no provider blocks inside modules, and provider aliases passed in explicitly (`spoke-network` takes `azurerm.hub`).
- Modules take existing resource groups, except `state-backend`, which owns its group and lock.
- Inputs are typed objects with `optional()` defaults and validation where a bad value would fail late in Azure.
- Collections use `for_each` with stable, readable keys, never `count` over lists, so adding an item never recreates others.
- Security defaults are on, and each exception is written next to its resource with a reason.

## Design decisions

**Governance**
- Management groups follow the Azure landing zone reference hierarchy, so policy and access are set once at the right level and inherited.
- One custom initiative, `lz-security-baseline`, is assigned at the top. It combines built-in policies (allowed locations, required tags on resource groups, secure transfer for storage, no public IPs on NICs, no privileged containers in AKS) with a custom policy that denies subnets without an NSG.
- `policy_enforce = false` switches the assignment to audit-only, so new rules can be reviewed against existing resources before they start to deny.

**Identity and Zero Trust**
- Access goes to Entra ID groups, never to individual users.
- Platform admins have standing Reader only. Owner is eligible through Privileged Identity Management, time-bound, and activated with a justification.
- A Conditional Access policy requires MFA for privileged groups. It starts in report-only mode so its impact can be checked in the sign-in logs first.
- AKS has local accounts disabled and uses Entra ID with Azure RBAC. Pods use workload identity, and nodes pull images with their managed identity. No passwords or keys are stored anywhere.
- Terraform state is reached with Entra ID only (`shared_access_key_enabled = false`, `use_azuread_auth = true`).

**Networking**
- Hub and spoke. All spoke egress goes through Azure Firewall with a `0.0.0.0/0` user-defined route, and AKS uses `outbound_type = userDefinedRouting`, so the cluster has no public outbound IP.
- The firewall runs as DNS proxy and the spokes use it as their DNS server. Private DNS zones live once in the hub, so private endpoints resolve the same way from every spoke.
- Every spoke subnet has its own NSG, which the policy baseline also enforces.
- The hub side of the peering is created with an aliased provider in the connectivity subscription, so one apply sets up both directions.

**AKS platform**
- Private cluster with the API server in the hub private DNS zone and no public FQDN.
- Azure CNI Overlay with Cilium as data plane and network policy engine: pods do not use VNet addresses, and network policy is enforced with eBPF.
- System pool runs critical add-ons only, across three zones, with ephemeral OS disks and encryption at host. Workload pools autoscale separately.
- Automatic patch upgrades and node image upgrades, Azure Policy add-on, image cleaner, Secrets Store CSI driver with rotation, Container Insights and Defender for Containers.
- Application Gateway for Containers for ingress. Terraform creates the Azure side and the ALB Controller's federated identity. The controller itself runs in the cluster.

**Pipeline and state**
- Separate state per layer and per container, so a pipeline identity only gets access to the state it owns.
- State storage is zone and geo redundant, versioned, soft-delete protected and locked against deletion.

## Security checks in CI

[`ci.yml`](.github/workflows/ci.yml) runs on every push and pull request. It needs no Azure credentials.

| Check | What it catches |
|---|---|
| `terraform fmt -check` | Formatting drift |
| `terraform validate` (every layer and module example) | Syntax, types, provider schema, module wiring |
| tflint (all rules plus the azurerm ruleset) | Unused declarations, missing types and descriptions, naming, invalid Azure values |
| Checkov | Azure misconfigurations against CIS and Microsoft benchmarks |
| Trivy config | Misconfigurations at HIGH and CRITICAL severity |

Accepted exceptions are written next to the resource with the reason, for example:

```hcl
#checkov:skip=CKV_AZURE_165:Single-region platform. Add geo-replication when a second region is added.
```

## Deploying

Prerequisites: Terraform 1.9 or later, Azure CLI, rights to create management groups at tenant root, and Entra ID P2 for PIM and Conditional Access.

```bash
# 1. Bootstrap state (local state on the first run)
cd layers/00-bootstrap
cp terraform.tfvars.example terraform.tfvars   # edit values
terraform init && terraform apply
# then uncomment the backend block and migrate:
terraform init -migrate-state -backend-config=backend.hcl

# 2-4. Each following layer
cd ../10-management
cp terraform.tfvars.example terraform.tfvars
cp backend.hcl.example backend.hcl
terraform init -backend-config=backend.hcl
terraform plan -out tfplan
terraform apply tfplan
```

Repeat for `20-connectivity` and `30-aks-platform`, passing the outputs of the earlier layers into `terraform.tfvars`.

In a pipeline (GitHub Actions or Azure DevOps), each layer gets its own workload identity federated with the repository, so no client secrets are stored. Plans run on pull requests and applies run on merge to `main` after approval.

## Mapping to the Well-Architected Framework

| Pillar | Where it shows |
|---|---|
| Security | Policy baseline, PIM, Conditional Access, private endpoints, private AKS, firewall with IDPS, no stored credentials |
| Reliability | Zone-redundant firewall, AKS node pools and registry, GZRS state with versioning and soft delete |
| Operational excellence | Reusable versioned modules, layered state, CI checks, consistent naming, central logging, automatic AKS upgrades |
| Cost optimization | Autoscaling node pools, firewall tier as a variable, required cost-center tag |
| Performance efficiency | CNI Overlay with Cilium eBPF data plane, ephemeral OS disks |

## Author

**Vimal Kumar K**, Azure platform and security engineer.
[LinkedIn](https://www.linkedin.com/in/vimalkumar-cloudengineer) · [Portfolio](https://portfolio.vimalk-official.workers.dev)

## License

[MIT](LICENSE)
