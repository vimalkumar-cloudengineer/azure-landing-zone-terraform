# Zero Trust access:
# - Access is granted to Entra ID groups, never to individual users.
# - Write roles are eligible through Privileged Identity Management only, so
#   nobody holds standing Owner or Contributor rights.
# - Privileged groups must use MFA (Conditional Access).
data "azuread_client_config" "current" {}

data "azurerm_role_definition" "builtin" {
  for_each = toset(flatten([
    for group in values(var.groups) : concat(group.standing_roles, group.eligible_roles)
  ]))

  name  = each.value
  scope = var.scope_id
}

locals {
  standing = merge([
    for key, group in var.groups : {
      for role in group.standing_roles : "${key}/${role}" => { group = key, role = role }
    }
  ]...)

  eligible = merge([
    for key, group in var.groups : {
      for role in group.eligible_roles : "${key}/${role}" => { group = key, role = role }
    }
  ]...)

  privileged_group_keys = [for key, group in var.groups : key if group.privileged]
}

resource "azuread_group" "this" {
  for_each = var.groups

  display_name     = "${var.group_name_prefix}-${each.key}"
  description      = each.value.description
  security_enabled = true
  owners           = [data.azuread_client_config.current.object_id]
}

resource "azurerm_role_assignment" "standing" {
  for_each = local.standing

  scope              = var.scope_id
  role_definition_id = data.azurerm_role_definition.builtin[each.value.role].id
  principal_id       = azuread_group.this[each.value.group].object_id
}

resource "time_static" "pim_start" {}

resource "azurerm_pim_eligible_role_assignment" "this" {
  for_each = local.eligible

  scope              = var.scope_id
  role_definition_id = data.azurerm_role_definition.builtin[each.value.role].id
  principal_id       = azuread_group.this[each.value.group].object_id
  justification      = "Activated through PIM only."

  schedule {
    start_date_time = time_static.pim_start.rfc3339

    expiration {
      duration_days = var.pim_eligibility_days
    }
  }
}

resource "azuread_conditional_access_policy" "privileged_mfa" {
  count = length(local.privileged_group_keys) > 0 ? 1 : 0

  display_name = "Require MFA for ${var.group_name_prefix} privileged groups"
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["all"]

    applications {
      included_applications = ["All"]
    }

    users {
      included_groups = [for key in local.privileged_group_keys : azuread_group.this[key].object_id]
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["mfa"]
  }
}
