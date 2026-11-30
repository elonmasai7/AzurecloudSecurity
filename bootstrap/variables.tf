variable "subscription_id" {
  description = "ID of the Azure subscription that hosts the Terraform state."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$", var.subscription_id))
    error_message = "subscription_id must be a valid GUID."
  }
}

variable "project_name" {
  description = "Short project identifier: 2-10 lowercase letters and digits."
  type        = string
  default     = "soc2"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,9}$", var.project_name))
    error_message = "project_name must be 2-10 characters, lowercase letters and digits, starting with a letter."
  }
}

variable "location" {
  description = "Azure region for the state storage."
  type        = string
  default     = "westeurope"
}

variable "allowed_ip_addresses" {
  description = "Public IPv4 addresses allowed to reach the state account (your workstation or CI egress). Single addresses only."
  type        = list(string)

  validation {
    condition     = length(var.allowed_ip_addresses) > 0 && alltrue([for ip in var.allowed_ip_addresses : can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}$", ip))])
    error_message = "Provide at least one IPv4 address, for example [\"203.0.113.10\"]. CIDR ranges are not accepted here."
  }
}

variable "log_retention_days" {
  description = "Retention in days for state access logs (30-730)."
  type        = number
  default     = 365

  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "log_retention_days must be between 30 and 730."
  }
}

variable "enable_resource_lock" {
  description = "Place a CanNotDelete lock on the state resource group. Remove it before destroying this stack."
  type        = bool
  default     = true
}

variable "maintainer" {
  description = "Maintainer recorded in the maintainer tag."
  type        = string
  default     = "elonmasai7"
}
