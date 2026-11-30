mock_provider "azurerm" {}

variables {
  name                       = "kv-soc2-test-001"
  resource_group_name        = "rg-soc2-test"
  location                   = "westeurope"
  tenant_id                  = "00000000-0000-0000-0000-000000000000"
  deployer_object_id         = "11111111-1111-1111-1111-111111111111"
  log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-soc2-test/providers/Microsoft.OperationalInsights/workspaces/log-soc2-test"
}

run "enforces_security_baseline" {
  command = plan

  assert {
    condition     = azurerm_key_vault.this.purge_protection_enabled == true
    error_message = "Purge protection must be enabled."
  }

  assert {
    condition     = azurerm_key_vault.this.rbac_authorization_enabled == true
    error_message = "RBAC authorisation must be enabled."
  }

  assert {
    condition     = azurerm_key_vault.this.public_network_access_enabled == false
    error_message = "Public network access must default to disabled."
  }
}

run "grants_deployer_admin_by_default" {
  command = plan

  assert {
    condition     = length(azurerm_role_assignment.deployer_admin) == 1
    error_message = "The deployer should receive Key Vault Administrator by default."
  }
}

run "skips_role_assignment_when_disabled" {
  command = plan

  variables {
    grant_deployer_admin = false
  }

  assert {
    condition     = length(azurerm_role_assignment.deployer_admin) == 0
    error_message = "No role assignment expected when grant_deployer_admin is false."
  }
}

run "rejects_retention_below_minimum" {
  command = plan

  variables {
    soft_delete_retention_days = 3
  }

  expect_failures = [var.soft_delete_retention_days]
}
