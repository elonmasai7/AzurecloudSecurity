terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      # azurerm_storage_container.storage_account_id (management-plane creation,
      # no data-plane access needed) requires a recent 4.x release.
      version = ">= 4.40, < 5.16"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
