locals {
  level_1 = { for key, child in var.children : key => child if child.parent == null }
  level_2 = { for key, child in var.children : key => child if child.parent != null }

  ids = merge(
    { root = azurerm_management_group.root.id },
    { for key, mg in azurerm_management_group.level_1 : key => mg.id },
    { for key, mg in azurerm_management_group.level_2 : key => mg.id },
  )
}

resource "azurerm_management_group" "root" {
  name                       = var.root.name
  display_name               = var.root.display_name
  parent_management_group_id = var.parent_management_group_id
}

resource "azurerm_management_group" "level_1" {
  for_each = local.level_1

  name                       = "${var.root.name}-${each.key}"
  display_name               = each.value.display_name
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "level_2" {
  for_each = local.level_2

  name                       = "${var.root.name}-${each.key}"
  display_name               = each.value.display_name
  parent_management_group_id = azurerm_management_group.level_1[each.value.parent].id
}

resource "azurerm_management_group_subscription_association" "this" {
  for_each = var.subscription_placement

  management_group_id = local.ids[each.value.management_group]
  subscription_id     = "/subscriptions/${each.value.subscription_id}"
}
