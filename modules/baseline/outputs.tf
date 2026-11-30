output "resource_group_name" {
  description = "Name of the resource group."
  value       = azurerm_resource_group.this.name
}

output "vnet_id" {
  description = "Resource ID of the virtual network."
  value       = module.networking.vnet_id
}

output "workload_subnet_id" {
  description = "Resource ID of the workload subnet."
  value       = module.networking.workload_subnet_id
}

output "storage_account_name" {
  description = "Name of the storage account."
  value       = module.storage.name
}

output "key_vault_name" {
  description = "Name of the Key Vault."
  value       = module.key_vault.name
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = module.monitoring.workspace_name
}

output "policy_assignment_ids" {
  description = "Resource IDs of the Azure Policy assignments."
  value       = module.policy.assignment_ids
}
