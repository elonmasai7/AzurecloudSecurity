variable "name_prefix" {
  description = "Prefix used to build resource names, for example 'soc2-dev'."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group that hosts the network resources."
  type        = string
}

variable "location" {
  description = "Azure region for the network resources."
  type        = string
}

variable "vnet_address_space" {
  description = "Address space of the virtual network, in CIDR notation."
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.vnet_address_space : can(cidrnetmask(cidr))])
    error_message = "Every entry in vnet_address_space must be a valid IPv4 CIDR block."
  }
}

variable "subnet_address_prefixes" {
  description = "Address prefixes of the workload subnet, in CIDR notation."
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.subnet_address_prefixes : can(cidrnetmask(cidr))])
    error_message = "Every entry in subnet_address_prefixes must be a valid IPv4 CIDR block."
  }
}

variable "private_endpoint_subnet_address_prefixes" {
  description = "Address prefixes of the private endpoint subnet, in CIDR notation."
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.private_endpoint_subnet_address_prefixes : can(cidrnetmask(cidr))])
    error_message = "Every entry in private_endpoint_subnet_address_prefixes must be a valid IPv4 CIDR block."
  }
}

variable "private_dns_zones" {
  description = "Private DNS zones to create and link to the VNet, keyed by a short logical name."
  type        = map(string)
  default = {
    blob      = "privatelink.blob.core.windows.net"
    key_vault = "privatelink.vaultcore.azure.net"
  }
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}
