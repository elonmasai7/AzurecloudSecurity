variable "subscription_id" {
  description = "ID of the Azure subscription being deployed into."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$", var.subscription_id))
    error_message = "subscription_id must be a valid GUID."
  }
}

variable "project_name" {
  description = "Short project identifier used in resource names: 2-10 lowercase letters and digits."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,9}$", var.project_name))
    error_message = "project_name must be 2-10 characters, lowercase letters and digits, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be one of: dev, test, prod."
  }
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
}

variable "vnet_address_space" {
  description = "Address space of the virtual network."
  type        = list(string)
}

variable "workload_subnet_prefixes" {
  description = "Address prefixes of the workload subnet. Must sit inside vnet_address_space."
  type        = list(string)
}

variable "private_endpoint_subnet_prefixes" {
  description = "Address prefixes of the private endpoint subnet. Must sit inside vnet_address_space."
  type        = list(string)
}

variable "log_retention_days" {
  description = "Log Analytics retention in days (30-730). Longer retention increases cost."
  type        = number
  default     = 90
}

variable "export_activity_log" {
  description = "Export the subscription Activity Log. Enable in one stack per subscription only."
  type        = bool
  default     = true
}

variable "storage_replication_type" {
  description = "Storage replication type: LRS, ZRS, GRS or RAGRS."
  type        = string
  default     = "GRS"
}

variable "key_vault_soft_delete_retention_days" {
  description = "Days a deleted Key Vault stays recoverable (7-90). Purge protection prevents earlier removal."
  type        = number
  default     = 90
}

variable "policy_effect" {
  description = "Azure Policy effect for the guardrail assignments: Audit, Deny or Disabled."
  type        = string
  default     = "Audit"
}

variable "grant_deployer_key_vault_admin" {
  description = "Grant the deploying identity Key Vault Administrator on the vault."
  type        = bool
  default     = true
}

variable "maintainer" {
  description = "Maintainer recorded in the maintainer tag."
  type        = string
  default     = "elonmasai7"
}

variable "extra_tags" {
  description = "Additional tags merged onto the standard tag set."
  type        = map(string)
  default     = {}
}
