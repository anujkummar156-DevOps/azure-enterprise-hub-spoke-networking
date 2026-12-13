output "hub_vnet_id" {
  description = "Resource ID of the Hub Virtual Network."
  value       = module.hub_vnet.vnet_id
}

output "azure_firewall_private_ip" {
  description = "Private IPv4 address of the Hub Azure Firewall Premium used as UDR next hop."
  value       = module.azure_firewall.firewall_private_ip
}

output "azure_firewall_public_ip" {
  description = "Public IPv4 address of the Hub Azure Firewall."
  value       = module.azure_firewall.firewall_public_ip
}

output "spoke_dev_vnet_id" {
  description = "Resource ID of the Development Spoke Virtual Network."
  value       = module.spoke_dev.vnet_id
}

output "spoke_prod_vnet_id" {
  description = "Resource ID of the Production Spoke Virtual Network."
  value       = module.spoke_prod.vnet_id
}

output "private_dns_zone_ids" {
  description = "Map of Private DNS Zone IDs linked across Hub and Spokes."
  value       = module.private_dns.zone_ids
}

output "private_endpoint_ips" {
  description = "Private IP addresses assigned to Private Endpoints in Production Spoke."
  value       = module.private_endpoints.private_endpoint_ips
}

output "vpn_gateway_public_ip" {
  description = "Public IP of the Hub VPN Gateway (if enabled)."
  value       = var.enable_vpn_gateway ? module.vpn_gateway[0].vpn_gateway_public_ip : null
}
