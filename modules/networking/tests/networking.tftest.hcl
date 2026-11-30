mock_provider "azurerm" {}

variables {
  name_prefix                              = "soc2-test"
  resource_group_name                      = "rg-soc2-test"
  location                                 = "westeurope"
  vnet_address_space                       = ["10.0.0.0/16"]
  subnet_address_prefixes                  = ["10.0.1.0/24"]
  private_endpoint_subnet_address_prefixes = ["10.0.2.0/24"]
}

run "creates_one_dns_zone_and_link_per_service" {
  command = plan

  assert {
    condition     = length(azurerm_private_dns_zone.this) == 2
    error_message = "Expected a private DNS zone for blob and Key Vault."
  }

  assert {
    condition     = length(azurerm_private_dns_zone_virtual_network_link.this) == 2
    error_message = "Every private DNS zone must be linked to the virtual network."
  }
}

run "rejects_invalid_vnet_cidr" {
  command = plan

  variables {
    vnet_address_space = ["not-a-cidr"]
  }

  expect_failures = [var.vnet_address_space]
}

run "rejects_invalid_private_endpoint_cidr" {
  command = plan

  variables {
    private_endpoint_subnet_address_prefixes = ["10.0.2.0/99"]
  }

  expect_failures = [var.private_endpoint_subnet_address_prefixes]
}
