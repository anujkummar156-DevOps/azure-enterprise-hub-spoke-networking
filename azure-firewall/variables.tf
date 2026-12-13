variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "environment_prefix" {
  type = string
}

variable "firewall_subnet_id" {
  type = string
}

variable "hub_cidr" {
  type = string
}

variable "spoke_dev_cidr" {
  type = string
}

variable "spoke_prod_cidr" {
  type = string
}

variable "onprem_cidrs" {
  type = list(string)
}

variable "tags" {
  type = map(string)
}
