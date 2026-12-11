# Zero Trust access to the platform:
# - Access is granted to Entra ID groups, never to individual users.
# - Platform admins hold no standing Owner rights. They are eligible through
#   Privileged Identity Management and activate it only when needed.
# - Privileged groups must use MFA (Conditional Access).
data "azuread_client_config" "current" {}

locals {
  builtin_roles = {
    owner  = "8e3af657-a8ff-443c-a75c-2fe8c4bcb635"
    reader = "acdd72a7-3385-48ef-bd42-f606fba81ae7"
  }

  privileged_groups = {
    platform_admins = "Platform administrators"
    aks_admins      = "AKS cluster administrators"
  }
}

resource "azuread_group" "privileged" {
  for_each = local.privileged_groups

  display_name     = "grp-${var.root_management_group.name}-${replace(each.key, "_", "-")}"
  description      = each.value
  security_enabled = true
  owners           = [data.azuread_client_config.current.object_id]
}

# Standing read access for day-to-day work.
resource "azurerm_role_assignment" "platform_reader" {
  scope              = azurerm_management_group.root.id
  role_definition_id = "${azurerm_management_group.root.id}/providers/Microsoft.Authorization/roleDefinitions/${local.builtin_roles.reader}"
  principal_id       = azuread_group.privileged["platform_admins"].object_id
}

resource "time_static" "pim_start" {}

# Owner only through PIM activation, time-bound and with justification.
resource "azurerm_pim_eligible_role_assignment" "platform_owner" {
  scope              = azurerm_management_group.root.id
  role_definition_id = "${azurerm_management_group.root.id}/providers/Microsoft.Authorization/roleDefinitions/${local.builtin_roles.owner}"
  principal_id       = azuread_group.privileged["platform_admins"].object_id
  justification      = "Platform administration through PIM activation only."

  schedule {
    start_date_time = time_static.pim_start.rfc3339

    expiration {
      duration_days = var.pim_eligibility_days
    }
  }
}

resource "azuread_conditional_access_policy" "privileged_mfa" {
  display_name = "Require MFA for privileged platform groups"
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["all"]

    applications {
      included_applications = ["All"]
    }

    users {
      included_groups = [for group in azuread_group.privileged : group.object_id]
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["mfa"]
  }
}
