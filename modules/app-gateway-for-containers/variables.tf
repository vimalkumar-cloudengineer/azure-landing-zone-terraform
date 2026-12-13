variable "name" {
  description = "Name of Application Gateway for Containers."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "subnet_id" {
  description = "Subnet delegated to Microsoft.ServiceNetworking/trafficControllers, at least /24."
  type        = string
}

variable "frontends" {
  description = "Frontend names to create."
  type        = set(string)
  default     = ["default"]
}

variable "oidc_issuer_url" {
  description = "OIDC issuer URL of the AKS cluster that runs the ALB Controller."
  type        = string
}

variable "controller_service_account" {
  description = "Namespace and service account of the ALB Controller in the cluster."
  type = object({
    namespace = string
    name      = string
  })
  default = {
    namespace = "azure-alb-system"
    name      = "alb-controller-sa"
  }
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
