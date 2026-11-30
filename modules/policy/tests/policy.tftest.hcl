mock_provider "azurerm" {}

variables {
  name_prefix       = "soc2-test"
  resource_group_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-soc2-test"
}

run "assigns_four_guardrails" {
  command = plan

  assert {
    condition     = length(azurerm_resource_group_policy_assignment.this) == 4
    error_message = "Expected four policy assignments."
  }
}

run "accepts_deny_effect" {
  command = plan

  variables {
    effect = "Deny"
  }

  assert {
    condition     = length(azurerm_resource_group_policy_assignment.this) == 4
    error_message = "Deny is a valid effect."
  }
}

run "rejects_unknown_effect" {
  command = plan

  variables {
    effect = "Block"
  }

  expect_failures = [var.effect]
}
