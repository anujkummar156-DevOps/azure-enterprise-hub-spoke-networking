resource "azurerm_virtual_network" "spoke_prod" {
  name                = "vnet-${var.environment_prefix}-spoke-prod-01"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags
}

resource "azurerm_subnet" "web" {
  name                 = "snet-${var.environment_prefix}-prod-web-01"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_prod.name
  address_prefixes     = [cidrsubnet(var.address_space[0], 8, 1)]
}

resource "azurerm_subnet" "app" {
  name                 = "snet-${var.environment_prefix}-prod-app-01"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_prod.name
  address_prefixes     = [cidrsubnet(var.address_space[0], 8, 2)]
}

resource "azurerm_subnet" "data" {
  name                 = "snet-${var.environment_prefix}-prod-data-01"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke_prod.name
  address_prefixes     = [cidrsubnet(var.address_space[0], 8, 3)]
}

resource "azurerm_subnet" "private_endpoints" {
  name                              = "snet-${var.environment_prefix}-prod-pe-01"
  resource_group_name               = var.resource_group_name
  virtual_network_name              = azurerm_virtual_network.spoke_prod.name
  address_prefixes                  = [cidrsubnet(var.address_space[0], 8, 4)]
  private_endpoint_network_policies = "Enabled"
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = var.web_nsg_id
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = var.app_nsg_id
}

resource "azurerm_subnet_network_security_group_association" "data" {
  subnet_id                 = azurerm_subnet.data.id
  network_security_group_id = var.data_nsg_id
}

resource "azurerm_subnet_network_security_group_association" "pe" {
  subnet_id                 = azurerm_subnet.private_endpoints.id
  network_security_group_id = var.pe_nsg_id
}

resource "azurerm_subnet_route_table_association" "web" {
  subnet_id      = azurerm_subnet.web.id
  route_table_id = var.route_table_id
}

resource "azurerm_subnet_route_table_association" "app" {
  subnet_id      = azurerm_subnet.app.id
  route_table_id = var.route_table_id
}

resource "azurerm_subnet_route_table_association" "data" {
  subnet_id      = azurerm_subnet.data.id
  route_table_id = var.route_table_id
}

resource "azurerm_subnet_route_table_association" "pe" {
  subnet_id      = azurerm_subnet.private_endpoints.id
  route_table_id = var.route_table_id
}

resource "azurerm_virtual_network_peering" "prod_to_hub" {
  name                         = "peer-spoke-prod-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = azurerm_virtual_network.spoke_prod.name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  use_remote_gateways          = var.use_remote_gateways
}

resource "azurerm_virtual_network_peering" "hub_to_prod" {
  name                         = "peer-hub-to-spoke-prod"
  resource_group_name          = var.hub_rg_name
  virtual_network_name         = var.hub_vnet_name
  remote_virtual_network_id    = azurerm_virtual_network.spoke_prod.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = var.use_remote_gateways
}
