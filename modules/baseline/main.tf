data "azurerm_client_config" "current" {}

# Globally unique suffix for names that Azure requires to be unique (storage,
# Key Vault). Also avoids collisions with soft-deleted vaults after a destroy.
resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.tags
}

module "monitoring" {
  source = "../monitoring"

  name_prefix         = local.name_prefix
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  subscription_id     = var.subscription_id
  retention_in_days   = var.log_retention_days
  export_activity_log = var.export_activity_log
  tags                = local.tags
}

module "networking" {
  source = "../networking"

  name_prefix                              = local.name_prefix
  resource_group_name                      = azurerm_resource_group.this.name
  location                                 = azurerm_resource_group.this.location
  vnet_address_space                       = var.vnet_address_space
  subnet_address_prefixes                  = var.workload_subnet_prefixes
  private_endpoint_subnet_address_prefixes = var.private_endpoint_subnet_prefixes
  tags                                     = local.tags
}

module "storage" {
  source = "../storage"

  name                       = local.storage_account_name
  resource_group_name        = azurerm_resource_group.this.name
  location                   = azurerm_resource_group.this.location
  replication_type           = var.storage_replication_type
  log_analytics_workspace_id = module.monitoring.workspace_id
  tags                       = local.tags
}

module "key_vault" {
  source = "../key-vault"

  name                       = local.key_vault_name
  resource_group_name        = azurerm_resource_group.this.name
  location                   = azurerm_resource_group.this.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days = var.key_vault_soft_delete_retention_days
  grant_deployer_admin       = var.grant_deployer_key_vault_admin
  deployer_object_id         = data.azurerm_client_config.current.object_id
  log_analytics_workspace_id = module.monitoring.workspace_id
  tags                       = local.tags
}

module "storage_private_endpoint" {
  source = "../private-endpoint"

  name                = "${local.storage_account_name}-blob"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  subnet_id           = module.networking.private_endpoint_subnet_id
  target_resource_id  = module.storage.id
  subresource_names   = ["blob"]
  private_dns_zone_id = module.networking.private_dns_zone_ids["blob"]
  tags                = local.tags
}

module "key_vault_private_endpoint" {
  source = "../private-endpoint"

  name                = "${local.key_vault_name}-vault"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  subnet_id           = module.networking.private_endpoint_subnet_id
  target_resource_id  = module.key_vault.id
  subresource_names   = ["vault"]
  private_dns_zone_id = module.networking.private_dns_zone_ids["key_vault"]
  tags                = local.tags
}

# Created last so a Deny effect can never block the initial deployment.
module "policy" {
  source = "../policy"

  name_prefix       = local.name_prefix
  resource_group_id = azurerm_resource_group.this.id
  effect            = var.policy_effect

  depends_on = [
    module.storage,
    module.key_vault,
  ]
}
