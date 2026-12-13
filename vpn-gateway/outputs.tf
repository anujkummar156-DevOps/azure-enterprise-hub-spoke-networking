output "vpn_gateway_id" {
  value = azurerm_virtual_network_gateway.hub.id
}

output "vpn_gateway_public_ip" {
  value = azurerm_public_ip.vpn_gw.ip_address
}

output "s2s_connection_id" {
  value = azurerm_virtual_network_gateway_connection.s2s_onprem.id
}
