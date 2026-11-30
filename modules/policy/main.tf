# Continuous enforcement. Terraform sets the secure state; Azure Policy keeps it
# that way by flagging (Audit) or blocking (Deny) later drift made outside code.
#
# Definition IDs are Microsoft built-ins, verified against the published
# definitions in github.com/Azure/azure-policy.

locals {
  built_in_policies = {
    storage-public-network-disabled = {
      definition_id = "b2982f36-99f2-4db5-8eff-283140c09693"
      display_name  = "Storage accounts should disable public network access"
    }
    storage-secure-transfer = {
      definition_id = "404c3081-a854-4457-ae30-26a93ef643f9"
      display_name  = "Secure transfer to storage accounts should be enabled"
    }
    key-vault-purge-protection = {
      definition_id = "0b60c0b2-2dc2-4e1c-b5c9-abbed971de53"
      display_name  = "Key vaults should have deletion protection enabled"
    }
    key-vault-soft-delete = {
      definition_id = "1e66c121-a66a-4b1f-9b83-0fd99bf0fc2d"
      display_name  = "Key vaults should have soft delete enabled"
    }
  }
}

resource "azurerm_resource_group_policy_assignment" "this" {
  for_each = local.built_in_policies

  name                 = "${var.name_prefix}-${each.key}"
  resource_group_id    = var.resource_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/${each.value.definition_id}"
  display_name         = each.value.display_name
  description          = "Managed by Terraform. Effect: ${var.effect}."

  parameters = jsonencode({
    effect = { value = var.effect }
  })
}
