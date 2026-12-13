output "private_endpoint_ips" {
  value = {
    blob     = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
    keyvault = azurerm_private_endpoint.keyvault.private_service_connection[0].private_ip_address
    sql      = azurerm_private_endpoint.sql.private_service_connection[0].private_ip_address
  }
}
