output "prod_web_nsg_id" {
  value = azurerm_network_security_group.prod_web.id
}

output "prod_app_nsg_id" {
  value = azurerm_network_security_group.prod_app.id
}

output "prod_data_nsg_id" {
  value = azurerm_network_security_group.prod_data.id
}

output "prod_pe_nsg_id" {
  value = azurerm_network_security_group.prod_pe.id
}

output "dev_app_nsg_id" {
  value = azurerm_network_security_group.dev_app.id
}

output "dev_pe_nsg_id" {
  value = azurerm_network_security_group.dev_pe.id
}
