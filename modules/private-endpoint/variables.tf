variable "name" {
  description = "Name stem for the endpoint and its service connection, for example 'st-soc2-dev-blob'."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group that hosts the private endpoint."
  type        = string
}

variable "location" {
  description = "Azure region. Must match the region of the virtual network."
  type        = string
}

variable "subnet_id" {
  description = "Resource ID of the subnet that hosts the private endpoint."
  type        = string
}

variable "target_resource_id" {
  description = "Resource ID of the PaaS resource the endpoint connects to."
  type        = string
}

variable "subresource_names" {
  description = "Target sub-resource (group ID), for example ['blob'] or ['vault']."
  type        = list(string)

  validation {
    condition     = length(var.subresource_names) == 1
    error_message = "Provide exactly one sub-resource name per private endpoint."
  }
}

variable "private_dns_zone_id" {
  description = "Resource ID of the private DNS zone that receives the endpoint's A record."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
