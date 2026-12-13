locals {
  dns_zones = {
    blob     = "privatelink.blob.core.windows.net"
    keyvault = "privatelink.vaultcore.azure.net"
    sql      = "privatelink.database.windows.net"
  }

  vnet_zone_links = flatten([
    for zone_key, zone_name in local.dns_zones : [
      for vnet_key, vnet_id in var.vnet_links : {
        link_key  = "${zone_key}-${vnet_key}"
        zone_key  = zone_key
        zone_name = zone_name
        vnet_key  = vnet_key
        vnet_id   = vnet_id
      }
    ]
  ])
}

resource "azurerm_private_dns_zone" "zones" {
  for_each            = local.dns_zones
  name                = each.value
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "links" {
  for_each              = { for item in local.vnet_zone_links : item.link_key => item }
  name                  = "link-${var.environment_prefix}-${each.value.link_key}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.zones[each.value.zone_key].name
  virtual_network_id    = each.value.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}
