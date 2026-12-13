variable "location" {
  description = "Primary Azure region for the hub-and-spoke network topology."
  type        = string
  default     = "eastus2"
}

variable "environment_prefix" {
  description = "Organization or landing zone naming prefix."
  type        = string
  default     = "ent"
}

variable "hub_address_space" {
  description = "CIDR block allocated to the Hub Virtual Network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "spoke_dev_address_space" {
  description = "CIDR block allocated to the Development Spoke Virtual Network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "spoke_prod_address_space" {
  description = "CIDR block allocated to the Production Spoke Virtual Network."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "onprem_address_spaces" {
  description = "On-premises CIDR prefixes routed over the Site-to-Site VPN Gateway."
  type        = list(string)
  default     = ["172.16.0.0/12", "192.168.0.0/16"]
}

variable "onprem_vpn_gateway_ip" {
  description = "Public IPv4 address of the on-premises VPN device."
  type        = string
  default     = "203.0.113.10"
}

variable "vpn_shared_key" {
  description = "IPsec pre-shared key for S2S VPN connection (supply via TF_VAR_vpn_shared_key or tfvars)."
  type        = string
  sensitive   = true
  default     = "CHANGE_ME_SECURE_PSK_VIA_ENV"
}

variable "enable_vpn_gateway" {
  description = "Toggle deployment of the Hub VPN Gateway and S2S/P2S connectivity."
  type        = bool
  default     = true
}

variable "p2s_client_address_pool" {
  description = "Address pool assigned to Point-to-Site VPN clients."
  type        = list(string)
  default     = ["172.20.0.0/24"]
}

variable "p2s_aad_tenant_id" {
  description = "Microsoft Entra ID tenant UUID for Point-to-Site VPN authentication."
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "p2s_aad_audience" {
  description = "Azure VPN Enterprise Application ID for Entra ID P2S authentication."
  type        = string
  default     = "41b23e61-6c1e-4545-b367-cd054e0ed4b4"
}

variable "sql_admin_username" {
  description = "SQL Server administrator login for Private Endpoint demo target."
  type        = string
  default     = "sqladmin_hubspoke"
}

variable "sql_admin_password" {
  description = "SQL Server administrator password (supply via TF_VAR_sql_admin_password)."
  type        = string
  sensitive   = true
  default     = "CHANGE_ME_STRONG_SQL_PASS!"
}

variable "tags" {
  description = "Standard governance tags applied across all network resources."
  type        = map(string)
  default = {
    Architecture = "Hub-and-Spoke"
    ManagedBy    = "Terraform"
    Owner        = "Platform-Networking"
    CostCenter   = "CC-CORE-NET-01"
  }
}
