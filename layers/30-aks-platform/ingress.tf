# Application Gateway for Containers, managed by the ALB Controller that runs
# in the cluster. Terraform owns the Azure side: the gateway, its subnet
# association, a frontend, and the controller's workload identity.
resource "azurerm_application_load_balancer" "platform" {
  name                = local.names.app_gateway_containers
  location            = var.location
  resource_group_name = azurerm_resource_group.platform.name
  tags                = var.tags
}

resource "azurerm_application_load_balancer_subnet_association" "platform" {
  name                         = "agc-subnet"
  application_load_balancer_id = azurerm_application_load_balancer.platform.id
  subnet_id                    = module.spoke.subnet_ids["agc"]
  tags                         = var.tags
}

resource "azurerm_application_load_balancer_frontend" "default" {
  name                         = "default"
  application_load_balancer_id = azurerm_application_load_balancer.platform.id
  tags                         = var.tags
}

resource "azurerm_user_assigned_identity" "alb_controller" {
  name                = "id-alb-controller-${module.naming.suffix}"
  location            = var.location
  resource_group_name = azurerm_resource_group.platform.name
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "alb_controller" {
  name                = "alb-controller"
  resource_group_name = azurerm_resource_group.platform.name
  parent_id           = azurerm_user_assigned_identity.alb_controller.id
  issuer              = module.aks.oidc_issuer_url
  subject             = "system:serviceaccount:azure-alb-system:alb-controller-sa"
  audience            = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "alb_config_manager" {
  scope                = azurerm_application_load_balancer.platform.id
  role_definition_name = "AppGw for Containers Configuration Manager"
  principal_id         = azurerm_user_assigned_identity.alb_controller.principal_id
}

resource "azurerm_role_assignment" "alb_subnet" {
  scope                = module.spoke.subnet_ids["agc"]
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.alb_controller.principal_id
}
