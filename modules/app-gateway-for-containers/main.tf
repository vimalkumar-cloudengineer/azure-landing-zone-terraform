# Terraform owns the Azure side of Application Gateway for Containers: the
# gateway, its subnet association, frontends, and the ALB Controller's
# workload identity. The controller itself runs in the cluster.
resource "azurerm_application_load_balancer" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_application_load_balancer_subnet_association" "this" {
  name                         = "subnet"
  application_load_balancer_id = azurerm_application_load_balancer.this.id
  subnet_id                    = var.subnet_id
  tags                         = var.tags
}

resource "azurerm_application_load_balancer_frontend" "this" {
  for_each = var.frontends

  name                         = each.value
  application_load_balancer_id = azurerm_application_load_balancer.this.id
  tags                         = var.tags
}

resource "azurerm_user_assigned_identity" "controller" {
  name                = "id-alb-controller-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "controller" {
  name                = "alb-controller"
  resource_group_name = var.resource_group_name
  parent_id           = azurerm_user_assigned_identity.controller.id
  issuer              = var.oidc_issuer_url
  subject             = "system:serviceaccount:${var.controller_service_account.namespace}:${var.controller_service_account.name}"
  audience            = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "configuration_manager" {
  scope                = azurerm_application_load_balancer.this.id
  role_definition_name = "AppGw for Containers Configuration Manager"
  principal_id         = azurerm_user_assigned_identity.controller.principal_id
}

resource "azurerm_role_assignment" "subnet" {
  scope                = var.subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.controller.principal_id
}
