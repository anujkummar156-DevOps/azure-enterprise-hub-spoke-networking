variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "environment_prefix" {
  type = string
}

variable "pe_subnet_id" {
  type = string
}

variable "private_dns_zone_ids" {
  type = map(string)
}

variable "sql_admin_username" {
  type = string
}

variable "sql_admin_password" {
  type      = string
  sensitive = true
}

variable "tags" {
  type = map(string)
}
