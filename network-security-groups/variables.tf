variable "location" {
  type = string
}

variable "environment_prefix" {
  type = string
}

variable "dev_rg_name" {
  type = string
}

variable "prod_rg_name" {
  type = string
}

variable "hub_rg_name" {
  type = string
}

variable "spoke_dev_cidr" {
  type = string
}

variable "spoke_prod_cidr" {
  type = string
}

variable "firewall_private_ip" {
  type = string
}

variable "onprem_cidrs" {
  type = list(string)
}

variable "tags" {
  type = map(string)
}
