variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "environment_prefix" {
  type = string
}

variable "address_space" {
  type = list(string)
}

variable "hub_vnet_id" {
  type = string
}

variable "hub_vnet_name" {
  type = string
}

variable "hub_rg_name" {
  type = string
}

variable "use_remote_gateways" {
  type    = bool
  default = false
}

variable "web_nsg_id" {
  type = string
}

variable "app_nsg_id" {
  type = string
}

variable "data_nsg_id" {
  type = string
}

variable "pe_nsg_id" {
  type = string
}

variable "route_table_id" {
  type = string
}

variable "tags" {
  type = map(string)
}
