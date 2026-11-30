output "resource_group_name" {
  description = "Name of the resource group."
  value       = module.baseline.resource_group_name
}

output "storage_account_name" {
  description = "Name of the storage account."
  value       = module.baseline.storage_account_name
}

output "key_vault_name" {
  description = "Name of the Key Vault."
  value       = module.baseline.key_vault_name
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = module.baseline.log_analytics_workspace_name
}

output "policy_assignment_ids" {
  description = "Resource IDs of the Azure Policy assignments."
  value       = module.baseline.policy_assignment_ids
}
