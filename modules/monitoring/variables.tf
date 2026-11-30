variable "name_prefix" {
  description = "Prefix used to build resource names, for example 'soc2-dev'."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group that hosts the Log Analytics workspace."
  type        = string
}

variable "location" {
  description = "Azure region for the Log Analytics workspace."
  type        = string
}

variable "subscription_id" {
  description = "ID of the subscription whose Activity Log is exported."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$", var.subscription_id))
    error_message = "subscription_id must be a valid GUID."
  }
}

variable "retention_in_days" {
  description = "Log retention in days. Azure accepts 30 to 730."
  type        = number
  default     = 90

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "retention_in_days must be between 30 and 730."
  }
}

variable "export_activity_log" {
  description = "Export the subscription Activity Log. Enable it in one stack per subscription only."
  type        = bool
  default     = true
}

variable "activity_log_categories" {
  description = "Activity Log categories exported to the workspace."
  type        = set(string)
  default = [
    "Administrative",
    "Security",
    "ServiceHealth",
    "Alert",
    "Recommendation",
    "Policy",
    "Autoscale",
    "ResourceHealth",
  ]
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
