locals {
  builtin = {
    # IDs of built-in policy definitions, the same in every tenant.
    allowed_locations             = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
    require_tag_on_resource_group = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025"
    storage_secure_transfer       = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"
    nic_no_public_ip              = "/providers/Microsoft.Authorization/policyDefinitions/83a86a26-fd1f-447c-b59d-e51f44264114"
    aks_no_privileged_containers  = "/providers/Microsoft.Authorization/policyDefinitions/95edb821-ddaf-4404-9732-666045e056b4"
  }
}

# Custom definition: every subnet must have an NSG, except the platform subnets
# where Azure does not allow one.
resource "azurerm_policy_definition" "deny_subnet_without_nsg" {
  name                = "deny-subnet-without-nsg"
  policy_type         = "Custom"
  mode                = "All"
  display_name        = "Subnets must have a network security group"
  description         = "Denies subnets that are created or updated without a network security group, except Azure platform subnets."
  management_group_id = var.definition_management_group_id

  metadata = jsonencode({
    category = "Network"
    version  = "1.0.0"
  })

  parameters = jsonencode({
    effect = {
      type          = "String"
      allowedValues = ["Audit", "Deny", "Disabled"]
      defaultValue  = "Deny"
      metadata      = { displayName = "Effect" }
    }
    excludedSubnets = {
      type = "Array"
      defaultValue = [
        "GatewaySubnet",
        "AzureFirewallSubnet",
        "AzureFirewallManagementSubnet",
        "AzureBastionSubnet",
        "RouteServerSubnet",
      ]
      metadata = { displayName = "Subnet names excluded from the rule" }
    }
  })

  policy_rule = jsonencode({
    "if" = {
      allOf = [
        { field = "type", equals = "Microsoft.Network/virtualNetworks/subnets" },
        { field = "name", notIn = "[parameters('excludedSubnets')]" },
        { field = "Microsoft.Network/virtualNetworks/subnets/networkSecurityGroup.id", exists = "false" },
      ]
    }
    "then" = { effect = "[parameters('effect')]" }
  })
}

resource "azurerm_management_group_policy_set_definition" "baseline" {
  name                = "lz-security-baseline"
  policy_type         = "Custom"
  display_name        = "Landing zone security baseline"
  description         = "Location, tagging, network and Kubernetes guardrails applied to every landing zone."
  management_group_id = var.definition_management_group_id

  metadata = jsonencode({
    category = "Landing zone"
    version  = "1.0.0"
  })

  parameters = jsonencode({
    allowedLocations = {
      type     = "Array"
      metadata = { displayName = "Allowed locations", strongType = "location" }
    }
  })

  policy_definition_reference {
    reference_id         = "allowedLocations"
    policy_definition_id = local.builtin.allowed_locations
    parameter_values = jsonencode({
      listOfAllowedLocations = { value = "[parameters('allowedLocations')]" }
    })
  }

  dynamic "policy_definition_reference" {
    for_each = toset(var.required_resource_group_tags)

    content {
      reference_id         = "requireTag-${policy_definition_reference.value}"
      policy_definition_id = local.builtin.require_tag_on_resource_group
      parameter_values = jsonencode({
        tagName = { value = policy_definition_reference.value }
      })
    }
  }

  policy_definition_reference {
    reference_id         = "storageSecureTransfer"
    policy_definition_id = local.builtin.storage_secure_transfer
    parameter_values = jsonencode({
      effect = { value = "Deny" }
    })
  }

  policy_definition_reference {
    reference_id         = "nicNoPublicIp"
    policy_definition_id = local.builtin.nic_no_public_ip
  }

  policy_definition_reference {
    reference_id         = "aksNoPrivilegedContainers"
    policy_definition_id = local.builtin.aks_no_privileged_containers
    parameter_values = jsonencode({
      effect = { value = "Deny" }
    })
  }

  policy_definition_reference {
    reference_id         = "subnetRequiresNsg"
    policy_definition_id = azurerm_policy_definition.deny_subnet_without_nsg.id
  }
}

resource "azurerm_management_group_policy_assignment" "baseline" {
  name                 = "lz-security-baseline"
  display_name         = "Landing zone security baseline"
  management_group_id  = var.assignment_management_group_id
  policy_definition_id = azurerm_management_group_policy_set_definition.baseline.id
  enforce              = var.enforce

  parameters = jsonencode({
    allowedLocations = { value = var.allowed_locations }
  })

  non_compliance_message {
    content = "This resource breaks the landing zone security baseline. See the platform README for the rules and how to request an exception."
  }
}
