module "naming" {
  source = "../../modules/naming"

  workload    = "tfstate"
  environment = var.environment
  location    = var.location
}

resource "azurerm_resource_group" "state" {
  name     = module.naming.names.resource_group
  location = var.location
  tags     = var.tags
}

resource "azurerm_management_lock" "state" {
  name       = "do-not-delete"
  scope      = azurerm_resource_group.state.id
  lock_level = "CanNotDelete"
  notes      = "Holds Terraform state for the landing zone."
}

resource "azurerm_storage_account" "state" {
  #checkov:skip=CKV2_AZURE_1:Microsoft-managed keys with infrastructure encryption. Add a customer-managed key if your standard requires it.
  #checkov:skip=CKV2_AZURE_33:State is reached over the storage firewall from the agent network. Add a private endpoint once the hub exists.
  #checkov:skip=CKV_AZURE_33:Queue service is not used.
  name                              = module.naming.names.storage_account
  resource_group_name               = azurerm_resource_group.state.name
  location                          = azurerm_resource_group.state.location
  account_kind                      = "StorageV2"
  account_tier                      = "Standard"
  account_replication_type          = "GZRS"
  min_tls_version                   = "TLS1_2"
  https_traffic_only_enabled        = true
  infrastructure_encryption_enabled = true
  allow_nested_items_to_be_public   = false
  shared_access_key_enabled         = false
  default_to_oauth_authentication   = true
  local_user_enabled                = false
  public_network_access_enabled     = var.public_network_access_enabled
  tags                              = var.tags

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = var.allowed_ip_ranges
  }

  blob_properties {
    versioning_enabled  = true
    change_feed_enabled = true

    delete_retention_policy {
      days = 30
    }

    container_delete_retention_policy {
      days = 30
    }
  }

  sas_policy {
    expiration_period = "01.00:00:00"
  }
}

resource "azurerm_storage_container" "state" {
  #checkov:skip=CKV2_AZURE_21:Bootstrap runs before Log Analytics exists. Blob read logging is added from the management layer.
  for_each = var.state_containers

  name                  = each.value
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

# Pipelines authenticate with Entra ID (OIDC), never with storage keys.
resource "azurerm_role_assignment" "state_contributor" {
  for_each = toset(var.state_contributor_principal_ids)

  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = each.value
}
