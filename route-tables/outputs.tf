output "spoke_dev_route_table_id" {
  value = azurerm_route_table.spoke_dev.id
}

output "spoke_prod_route_table_id" {
  value = azurerm_route_table.spoke_prod.id
}
