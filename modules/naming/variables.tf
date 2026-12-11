variable "workload" {
  description = "Short workload or platform name, lowercase letters and digits only (for example: platform, hub, aks)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,10}$", var.workload))
    error_message = "workload must be 2-10 lowercase letters or digits."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be one of: dev, test, prod."
  }
}

variable "location" {
  description = "Azure region name, for example centralindia."
  type        = string
}

variable "instance" {
  description = "Instance number, used when the same workload is deployed more than once in a region."
  type        = string
  default     = "001"

  validation {
    condition     = can(regex("^[0-9]{3}$", var.instance))
    error_message = "instance must be three digits, for example 001."
  }
}
