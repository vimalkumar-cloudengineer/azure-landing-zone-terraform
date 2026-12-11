variable "name" {
  description = "Name of the AKS cluster."
  type        = string
}

variable "location" {
  description = "Azure region for the cluster."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group for the cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes minor version, for example 1.31. Null uses the current AKS default."
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "AKS control plane tier. Standard includes the uptime SLA."
  type        = string
  default     = "Standard"
}

variable "node_subnet_id" {
  description = "Subnet for the node pools."
  type        = string
}

variable "virtual_network_id" {
  description = "Spoke virtual network. The cluster identity gets Network Contributor on it."
  type        = string
}

variable "route_table_id" {
  description = "Route table attached to the node subnet. Needed for user-defined routing outbound."
  type        = string
}

variable "private_dns_zone_id" {
  description = "Private DNS zone for the API server, for example privatelink.centralindia.azmk8s.io, hosted in the hub."
  type        = string
}

variable "admin_group_object_ids" {
  description = "Entra ID groups that get cluster admin through Azure RBAC."
  type        = list(string)
}

variable "log_analytics_workspace_id" {
  description = "Workspace for Container Insights and Defender for Containers."
  type        = string
}

variable "network" {
  description = "Overlay pod and service ranges. They must not overlap any routed network."
  type = object({
    pod_cidr       = string
    service_cidr   = string
    dns_service_ip = string
  })
  default = {
    pod_cidr       = "192.168.0.0/16"
    service_cidr   = "172.16.0.0/16"
    dns_service_ip = "172.16.0.10"
  }
}

variable "system_node_pool" {
  description = "Size of the system node pool. It only runs critical add-ons."
  type = object({
    vm_size   = optional(string, "Standard_D4ds_v5")
    min_count = optional(number, 3)
    max_count = optional(number, 5)
  })
  default = {}
}

variable "user_node_pools" {
  description = "Additional user node pools for workloads, keyed by pool name (max 12 characters)."
  type = map(object({
    vm_size   = optional(string, "Standard_D4ds_v5")
    min_count = optional(number, 2)
    max_count = optional(number, 10)
    labels    = optional(map(string), {})
    taints    = optional(list(string), [])
  }))
  default = {
    apps = {}
  }
}

variable "availability_zones" {
  description = "Availability zones for the node pools."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
