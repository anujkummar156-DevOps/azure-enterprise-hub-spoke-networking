resource "azurerm_resource_group" "hub" {
  name     = "rg-${var.environment_prefix}-hub-net-01"
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "spoke_dev" {
  name     = "rg-${var.environment_prefix}-spoke-dev-01"
  location = var.location
  tags     = merge(var.tags, { Environment = "Development" })
}

resource "azurerm_resource_group" "spoke_prod" {
  name     = "rg-${var.environment_prefix}-spoke-prod-01"
  location = var.location
  tags     = merge(var.tags, { Environment = "Production" })
}

module "hub_vnet" {
  source              = "./hub-vnet"
  resource_group_name = azurerm_resource_group.hub.name
  location            = azurerm_resource_group.hub.location
  environment_prefix  = var.environment_prefix
  address_space       = var.hub_address_space
  tags                = var.tags
}

module "azure_firewall" {
  source              = "./azure-firewall"
  resource_group_name = azurerm_resource_group.hub.name
  location            = azurerm_resource_group.hub.location
  environment_prefix  = var.environment_prefix
  firewall_subnet_id  = module.hub_vnet.firewall_subnet_id
  hub_cidr            = var.hub_address_space[0]
  spoke_dev_cidr      = var.spoke_dev_address_space[0]
  spoke_prod_cidr     = var.spoke_prod_address_space[0]
  onprem_cidrs        = var.onprem_address_spaces
  tags                = var.tags
}

module "vpn_gateway" {
  count               = var.enable_vpn_gateway ? 1 : 0
  source              = "./vpn-gateway"
  resource_group_name = azurerm_resource_group.hub.name
  location            = azurerm_resource_group.hub.location
  environment_prefix  = var.environment_prefix
  gateway_subnet_id   = module.hub_vnet.gateway_subnet_id
  onprem_gateway_ip   = var.onprem_vpn_gateway_ip
  onprem_cidrs        = var.onprem_address_spaces
  vpn_shared_key      = var.vpn_shared_key
  p2s_address_pool    = var.p2s_client_address_pool
  p2s_aad_tenant_id   = var.p2s_aad_tenant_id
  p2s_aad_audience    = var.p2s_aad_audience
  tags                = var.tags
}

module "nsgs" {
  source              = "./network-security-groups"
  location            = var.location
  environment_prefix  = var.environment_prefix
  dev_rg_name         = azurerm_resource_group.spoke_dev.name
  prod_rg_name        = azurerm_resource_group.spoke_prod.name
  hub_rg_name         = azurerm_resource_group.hub.name
  spoke_dev_cidr      = var.spoke_dev_address_space[0]
  spoke_prod_cidr     = var.spoke_prod_address_space[0]
  firewall_private_ip = module.azure_firewall.firewall_private_ip
  onprem_cidrs        = var.onprem_address_spaces
  tags                = var.tags
}

module "route_tables" {
  source              = "./route-tables"
  location            = var.location
  environment_prefix  = var.environment_prefix
  dev_rg_name         = azurerm_resource_group.spoke_dev.name
  prod_rg_name        = azurerm_resource_group.spoke_prod.name
  firewall_private_ip = module.azure_firewall.firewall_private_ip
  spoke_dev_cidr      = var.spoke_dev_address_space[0]
  spoke_prod_cidr     = var.spoke_prod_address_space[0]
  onprem_cidrs        = var.onprem_address_spaces
  tags                = var.tags
}

module "spoke_dev" {
  source              = "./spoke-dev"
  resource_group_name = azurerm_resource_group.spoke_dev.name
  location            = azurerm_resource_group.spoke_dev.location
  environment_prefix  = var.environment_prefix
  address_space       = var.spoke_dev_address_space
  hub_vnet_id         = module.hub_vnet.vnet_id
  hub_vnet_name       = module.hub_vnet.vnet_name
  hub_rg_name         = azurerm_resource_group.hub.name
  use_remote_gateways = var.enable_vpn_gateway
  app_nsg_id          = module.nsgs.dev_app_nsg_id
  pe_nsg_id           = module.nsgs.dev_pe_nsg_id
  route_table_id      = module.route_tables.spoke_dev_route_table_id
  tags                = merge(var.tags, { Environment = "Development" })

  depends_on = [module.vpn_gateway]
}

module "spoke_prod" {
  source              = "./spoke-prod"
  resource_group_name = azurerm_resource_group.spoke_prod.name
  location            = azurerm_resource_group.spoke_prod.location
  environment_prefix  = var.environment_prefix
  address_space       = var.spoke_prod_address_space
  hub_vnet_id         = module.hub_vnet.vnet_id
  hub_vnet_name       = module.hub_vnet.vnet_name
  hub_rg_name         = azurerm_resource_group.hub.name
  use_remote_gateways = var.enable_vpn_gateway
  web_nsg_id          = module.nsgs.prod_web_nsg_id
  app_nsg_id          = module.nsgs.prod_app_nsg_id
  data_nsg_id         = module.nsgs.prod_data_nsg_id
  pe_nsg_id           = module.nsgs.prod_pe_nsg_id
  route_table_id      = module.route_tables.spoke_prod_route_table_id
  tags                = merge(var.tags, { Environment = "Production" })

  depends_on = [module.vpn_gateway]
}

module "private_dns" {
  source              = "./private-dns"
  resource_group_name = azurerm_resource_group.hub.name
  environment_prefix  = var.environment_prefix
  vnet_links = {
    hub        = module.hub_vnet.vnet_id
    spoke-dev  = module.spoke_dev.vnet_id
    spoke-prod = module.spoke_prod.vnet_id
  }
  tags = var.tags
}

module "private_endpoints" {
  source               = "./private-endpoints"
  resource_group_name  = azurerm_resource_group.spoke_prod.name
  location             = azurerm_resource_group.spoke_prod.location
  environment_prefix   = var.environment_prefix
  pe_subnet_id         = module.spoke_prod.pe_subnet_id
  private_dns_zone_ids = module.private_dns.zone_ids
  sql_admin_username   = var.sql_admin_username
  sql_admin_password   = var.sql_admin_password
  tags                 = merge(var.tags, { Environment = "Production" })
}
