variable "workload_subscription_id" {
  description = "Subscription for the AKS platform (a corp landing zone)."
  type        = string
}

variable "connectivity_subscription_id" {
  description = "Subscription that holds the hub network."
  type        = string
}

variable "location" {
  description = "Azure region for the platform."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names."
  type        = string
  default     = "prod"
}

variable "spoke_address_space" {
  description = "Address space of the spoke virtual network."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Prefixes for the node, Application Gateway for Containers and private endpoint subnets."
  type = object({
    nodes             = string
    agc               = string
    private_endpoints = string
  })
}

variable "hub" {
  description = "Outputs of layers/20-connectivity."
  type = object({
    virtual_network_id   = string
    firewall_private_ip  = string
    private_dns_zone_ids = map(string)
  })
}

variable "log_analytics_workspace_id" {
  description = "Central workspace from layers/10-management."
  type        = string
}

variable "aks_admin_group_object_ids" {
  description = "Entra ID groups with cluster admin rights (from layers/10-management)."
  type        = list(string)
}

variable "kubernetes_version" {
  description = "Kubernetes minor version. Null uses the AKS default."
  type        = string
  default     = null
}

variable "user_node_pools" {
  description = "Workload node pools keyed by name."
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

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
