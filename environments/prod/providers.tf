provider "azurerm" {
  subscription_id = var.subscription_id

  # Storage shared-key authorisation is disabled on the account, so the
  # provider must use Entra ID for any storage data-plane calls.
  storage_use_azuread = true

  features {}
}
