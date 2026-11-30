output "vnet_id" {
  description = "Resource ID of the virtual network."
  value       = azurerm_virtual_network.this.id
}

output "workload_subnet_id" {
  description = "Resource ID of the workload subnet."
  value       = azurerm_subnet.workload.id
}

output "private_endpoint_subnet_id" {
  description = "Resource ID of the private endpoint subnet."
  value       = azurerm_subnet.private_endpoints.id
}

output "nsg_id" {
  description = "Resource ID of the baseline network security group."
  value       = azurerm_network_security_group.baseline.id
}

output "private_dns_zone_ids" {
  description = "Resource IDs of the private DNS zones, keyed by logical name."
  value       = { for key, zone in azurerm_private_dns_zone.this : key => zone.id }
}
