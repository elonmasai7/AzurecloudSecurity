output "assignment_ids" {
  description = "Resource IDs of the policy assignments, keyed by policy."
  value       = { for key, assignment in azurerm_resource_group_policy_assignment.this : key => assignment.id }
}
