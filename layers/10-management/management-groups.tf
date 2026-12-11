# Hierarchy based on the Azure landing zone reference architecture:
#
# <root>
# ├── platform
# │   ├── management
# │   ├── connectivity
# │   └── identity
# ├── landing-zones
# │   ├── corp
# │   └── online
# ├── sandbox
# └── decommissioned
locals {
  level_1 = {
    platform       = "Platform"
    landing-zones  = "Landing zones"
    sandbox        = "Sandbox"
    decommissioned = "Decommissioned"
  }

  level_2 = {
    management   = { parent = "platform", display_name = "Management" }
    connectivity = { parent = "platform", display_name = "Connectivity" }
    identity     = { parent = "platform", display_name = "Identity" }
    corp         = { parent = "landing-zones", display_name = "Corp" }
    online       = { parent = "landing-zones", display_name = "Online" }
  }

  management_group_ids = merge(
    { for key, mg in azurerm_management_group.level_1 : key => mg.id },
    { for key, mg in azurerm_management_group.level_2 : key => mg.id },
  )
}

resource "azurerm_management_group" "root" {
  name         = var.root_management_group.name
  display_name = var.root_management_group.display_name
}

resource "azurerm_management_group" "level_1" {
  for_each = local.level_1

  name                       = "${var.root_management_group.name}-${each.key}"
  display_name               = each.value
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "level_2" {
  for_each = local.level_2

  name                       = "${var.root_management_group.name}-${each.key}"
  display_name               = each.value.display_name
  parent_management_group_id = azurerm_management_group.level_1[each.value.parent].id
}

resource "azurerm_management_group_subscription_association" "this" {
  for_each = var.subscription_placement

  management_group_id = local.management_group_ids[each.value.management_group]
  subscription_id     = "/subscriptions/${each.value.subscription_id}"
}
