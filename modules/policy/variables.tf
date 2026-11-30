variable "name_prefix" {
  description = "Prefix used to build assignment names, for example 'soc2-dev'. Keep it short: assignment names are limited to 64 characters."
  type        = string
}

variable "resource_group_id" {
  description = "Resource ID of the resource group the policies are assigned to."
  type        = string
}

variable "effect" {
  description = "Policy effect. Audit reports non-compliance; Deny blocks non-compliant changes."
  type        = string
  default     = "Audit"

  validation {
    condition     = contains(["Audit", "Deny", "Disabled"], var.effect)
    error_message = "effect must be one of: Audit, Deny, Disabled."
  }
}
