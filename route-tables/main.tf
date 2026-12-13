resource "azurerm_route_table" "spoke_dev" {
  name                          = "rt-${var.environment_prefix}-spoke-dev-01"
  location                      = var.location
  resource_group_name           = var.dev_rg_name
  bgp_route_propagation_enabled = false
  tags                          = merge(var.tags, { Environment = "Development" })

  route {
    name                   = "udr-default-to-azfw"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip
  }

  route {
    name                   = "udr-prod-spoke-via-azfw"
    address_prefix         = var.spoke_prod_cidr
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip
  }

  dynamic "route" {
    for_each = var.onprem_cidrs
    content {
      name                   = "udr-onprem-${replace(route.value, "/[./]/", "-")}"
      address_prefix         = route.value
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = var.firewall_private_ip
    }
  }
}

resource "azurerm_route_table" "spoke_prod" {
  name                          = "rt-${var.environment_prefix}-spoke-prod-01"
  location                      = var.location
  resource_group_name           = var.prod_rg_name
  bgp_route_propagation_enabled = false
  tags                          = merge(var.tags, { Environment = "Production" })

  route {
    name                   = "udr-default-to-azfw"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip
  }

  route {
    name                   = "udr-dev-spoke-via-azfw"
    address_prefix         = var.spoke_dev_cidr
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip
  }

  dynamic "route" {
    for_each = var.onprem_cidrs
    content {
      name                   = "udr-onprem-${replace(route.value, "/[./]/", "-")}"
      address_prefix         = route.value
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = var.firewall_private_ip
    }
  }
}
