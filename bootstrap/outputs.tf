output "resource_group_name" {
  description = "Resource group that holds the state storage."
  value       = azurerm_resource_group.state.name
}

output "storage_account_name" {
  description = "Storage account that holds Terraform state."
  value       = azurerm_storage_account.state.name
}

output "container_name" {
  description = "Blob container that holds Terraform state."
  value       = azurerm_storage_container.state.name
}

output "backend_hcl" {
  description = "Contents for environments/<env>/backend.hcl. Replace <env> in the key."
  value       = <<-EOT
    resource_group_name  = "${azurerm_resource_group.state.name}"
    storage_account_name = "${azurerm_storage_account.state.name}"
    container_name       = "${azurerm_storage_container.state.name}"
    key                  = "azure-soc2/<env>.tfstate"
    use_azuread_auth     = true
  EOT
}
