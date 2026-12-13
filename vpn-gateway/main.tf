resource "azurerm_public_ip" "vpn_gw" {
  name                = "pip-${var.environment_prefix}-vpngw-01"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_virtual_network_gateway" "hub" {
  name                = "vpngw-${var.environment_prefix}-hub-01"
  location            = var.location
  resource_group_name = var.resource_group_name
  type                = "Vpn"
  vpn_type            = "RouteBased"
  active_active       = false
  enable_bgp          = true
  sku                 = "VpnGw2AZ"
  generation          = "Generation2"
  tags                = var.tags

  bgp_settings {
    asn = 65515
  }

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.vpn_gw.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = var.gateway_subnet_id
  }

  vpn_client_configuration {
    address_space        = var.p2s_address_pool
    vpn_auth_types       = ["AAD"]
    vpn_client_protocols = ["OpenVPN"]
    aad_tenant           = "https://login.microsoftonline.com/${var.p2s_aad_tenant_id}/"
    aad_audience         = var.p2s_aad_audience
    aad_issuer           = "https://sts.windows.net/${var.p2s_aad_tenant_id}/"
  }
}

resource "azurerm_local_network_gateway" "onprem" {
  name                = "lgw-${var.environment_prefix}-onprem-dc-01"
  location            = var.location
  resource_group_name = var.resource_group_name
  gateway_address     = var.onprem_gateway_ip
  address_space       = var.onprem_cidrs
  tags                = var.tags

  bgp_settings {
    asn                 = 65010
    bgp_peering_address = "172.16.0.254"
  }
}

resource "azurerm_virtual_network_gateway_connection" "s2s_onprem" {
  name                       = "cn-${var.environment_prefix}-hub-to-onprem"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.hub.id
  local_network_gateway_id   = azurerm_local_network_gateway.onprem.id
  shared_key                 = var.vpn_shared_key
  enable_bgp                 = true
  dpd_timeout_seconds        = 45
  tags                       = var.tags

  ipsec_policy {
    dh_group         = "DHGroup14"
    ike_encryption   = "AES256"
    ike_integrity    = "SHA256"
    ipsec_encryption = "GCMAES256"
    ipsec_integrity  = "GCMAES256"
    pfs_group        = "PFS2048"
    sa_datasize      = 102400000
    sa_lifetime      = 27000
  }
}
