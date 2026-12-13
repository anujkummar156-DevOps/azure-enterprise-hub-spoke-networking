variable "resource_group_name" {
  description = "Hub Resource Group name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "environment_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "address_space" {
  description = "Hub VNet CIDR address space."
  type        = list(string)
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
}
