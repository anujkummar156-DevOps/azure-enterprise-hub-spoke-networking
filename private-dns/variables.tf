variable "resource_group_name" {
  type = string
}

variable "environment_prefix" {
  type = string
}

variable "vnet_links" {
  description = "Map of VNet names to VNet IDs linked to Private DNS zones."
  type        = map(string)
}

variable "tags" {
  type = map(string)
}
