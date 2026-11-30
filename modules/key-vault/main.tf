# Key Vault with RBAC authorisation, purge protection, no public network path,
# and audit logging. Purge protection means a deleted vault (and its name)
# stays reserved for the soft-delete retention period. That is intentional.

resource "azurerm_key_vault" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  tenant_id           = var.tenant_id
  sku_name            = "standard"

  purge_protection_enabled   = true
  soft_delete_retention_days = var.soft_delete_retention_days

  rbac_authorization_enabled    = true
  public_network_access_enabled = var.public_network_access_enabled

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  tags = var.tags
}

resource "azurerm_role_assignment" "deployer_admin" {
  count = var.grant_deployer_admin ? 1 : 0

  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = var.deployer_object_id
}

resource "azurerm_monitor_diagnostic_setting" "audit" {
  name                       = "diag-${var.name}-audit"
  target_resource_id         = azurerm_key_vault.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "audit"
  }
}
