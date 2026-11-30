# Remote state storage for the environment stacks. This stack is applied once,
# with local state, and is deliberately tiny.
#
# Trade-off, stated plainly: the state account must be reachable from wherever
# Terraform runs, so it keeps a public endpoint but denies everything except the
# listed IP addresses. Identity-based access only; no account keys.

data "azurerm_client_config" "current" {}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

locals {
  tags = {
    project          = var.project_name
    purpose          = "terraform-state"
    managed_by       = "terraform"
    maintainer       = var.maintainer
    compliance_scope = "soc2-aligned"
  }
}

resource "azurerm_resource_group" "state" {
  name     = "rg-tfstate-${var.project_name}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "state" {
  # checkov:skip=CKV_AZURE_59:State must be reachable from the operator and CI; access is limited to an IP allow-list with default-deny.
  # checkov:skip=CKV2_AZURE_33:No private endpoint: Terraform runs outside the VNet. Revisit when CI runs on self-hosted runners in the VNet.
  # checkov:skip=CKV_AZURE_206:Replication is GRS; ZRS/GZRS is a cost decision for the operator.
  name                = "sttfstate${var.project_name}${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.state.name
  location            = azurerm_resource_group.state.location

  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "GRS"

  public_network_access_enabled    = true
  allow_nested_items_to_be_public  = false
  cross_tenant_replication_enabled = false
  shared_access_key_enabled        = false
  default_to_oauth_authentication  = true

  min_tls_version                   = "TLS1_2"
  https_traffic_only_enabled        = true
  infrastructure_encryption_enabled = true

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = var.allowed_ip_addresses
  }

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 30
    }

    container_delete_retention_policy {
      days = 30
    }
  }

  tags = local.tags
}

resource "azurerm_storage_container" "state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

# The operator needs data access to read and write state through Entra ID.
resource "azurerm_role_assignment" "state_contributor" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

# State holds sensitive values and controls the whole estate, so every read,
# write and delete against it is logged.
resource "azurerm_log_analytics_workspace" "state" {
  name                = "log-tfstate-${var.project_name}"
  resource_group_name = azurerm_resource_group.state.name
  location            = azurerm_resource_group.state.location
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = local.tags
}

resource "azurerm_monitor_diagnostic_setting" "state_blob" {
  name                       = "diag-${azurerm_storage_account.state.name}-blob"
  target_resource_id         = "${azurerm_storage_account.state.id}/blobServices/default"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.state.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }
}

resource "azurerm_management_lock" "state" {
  count = var.enable_resource_lock ? 1 : 0

  name       = "lock-tfstate"
  scope      = azurerm_resource_group.state.id
  lock_level = "CanNotDelete"
  notes      = "Protects Terraform state. Remove deliberately before destroying."
}
