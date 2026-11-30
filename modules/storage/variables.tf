variable "name" {
  description = "Globally unique storage account name: 3-24 characters, lowercase letters and digits only."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account name must be 3-24 characters of lowercase letters and digits."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group that hosts the storage account."
  type        = string
}

variable "location" {
  description = "Azure region for the storage account."
  type        = string
}

variable "replication_type" {
  description = "Replication type: LRS, ZRS, GRS or RAGRS."
  type        = string
  default     = "GRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS"], var.replication_type)
    error_message = "replication_type must be one of LRS, ZRS, GRS, RAGRS."
  }
}

variable "soft_delete_retention_days" {
  description = "Days that deleted blobs and containers remain recoverable (1-365)."
  type        = number
  default     = 7

  validation {
    condition     = var.soft_delete_retention_days >= 1 && var.soft_delete_retention_days <= 365
    error_message = "soft_delete_retention_days must be between 1 and 365."
  }
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace that receives blob audit logs."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
