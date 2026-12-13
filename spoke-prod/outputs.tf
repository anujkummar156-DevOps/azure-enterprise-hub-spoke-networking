output "vnet_id" {
  value = azurerm_virtual_network.spoke_prod.id
}

output "vnet_name" {
  value = azurerm_virtual_network.spoke_prod.name
}

output "web_subnet_id" {
  value = azurerm_subnet.web.id
}

output "app_subnet_id" {
  value = azurerm_subnet.app.id
}

output "data_subnet_id" {
  value = azurerm_subnet.data.id
}

output "pe_subnet_id" {
  value = azurerm_subnet.private_endpoints.id
}
