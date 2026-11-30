variable "name" {
  description = "Key Vault name: 3-24 characters, letters, digits and hyphens, starting with a letter."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "Key Vault name must be 3-24 characters, start with a letter, and contain only letters, digits and hyphens."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group that hosts the Key Vault."
  type        = string
}

variable "location" {
  description = "Azure region for the Key Vault."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID that owns the Key Vault."
  type        = string
}

variable "soft_delete_retention_days" {
  description = "Days a deleted vault stays recoverable (7-90). With purge protection it cannot be purged earlier."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "soft_delete_retention_days must be between 7 and 90."
  }
}

variable "public_network_access_enabled" {
  description = "Allow the public endpoint. Keep false and add a private endpoint for real workloads."
  type        = bool
  default     = false
}

variable "grant_deployer_admin" {
  description = "Grant the deploying principal the Key Vault Administrator role (RBAC mode has no implicit access)."
  type        = bool
  default     = true
}

variable "deployer_object_id" {
  description = "Object ID of the deploying principal. Used only when grant_deployer_admin is true."
  type        = string
  default     = null
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace that receives Key Vault audit logs."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
