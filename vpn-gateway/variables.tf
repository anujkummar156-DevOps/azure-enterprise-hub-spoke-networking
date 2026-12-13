variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "environment_prefix" {
  type = string
}

variable "gateway_subnet_id" {
  type = string
}

variable "onprem_gateway_ip" {
  type = string
}

variable "onprem_cidrs" {
  type = list(string)
}

variable "vpn_shared_key" {
  type      = string
  sensitive = true
}

variable "p2s_address_pool" {
  type = list(string)
}

variable "p2s_aad_tenant_id" {
  type = string
}

variable "p2s_aad_audience" {
  type = string
}

variable "tags" {
  type = map(string)
}
