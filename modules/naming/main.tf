# Naming follows the Cloud Adoption Framework abbreviation guidance:
# <resource-type>-<workload>-<environment>-<region>-<instance>
locals {
  region_short = {
    centralindia  = "cin"
    southindia    = "sin"
    westindia     = "win"
    uaenorth      = "uan"
    uaecentral    = "uac"
    westeurope    = "weu"
    northeurope   = "neu"
    eastus        = "eus"
    eastus2       = "eus2"
    westus3       = "wus3"
    southeastasia = "sea"
  }

  region = lookup(local.region_short, var.location, var.location)
  suffix = "${var.workload}-${var.environment}-${local.region}-${var.instance}"

  # Some resource types only allow lowercase letters and digits.
  compact_suffix = replace(local.suffix, "-", "")
}
