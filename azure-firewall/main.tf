resource "azurerm_public_ip" "firewall" {
  name                = "pip-${var.environment_prefix}-azfw-01"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_firewall_policy" "hub" {
  name                     = "afwp-${var.environment_prefix}-hub-premium-01"
  location                 = var.location
  resource_group_name      = var.resource_group_name
  sku                      = "Premium"
  threat_intelligence_mode = "Deny"

  dns {
    proxy_enabled = true
  }

  intrusion_detection {
    mode = "Deny"
  }

  tags = var.tags
}

resource "azurerm_firewall_policy_rule_collection_group" "hub_security" {
  name               = "rcg-enterprise-egress-and-east-west"
  firewall_policy_id = azurerm_firewall_policy.hub.id
  priority           = 100

  network_rule_collection {
    name     = "nrc-core-infrastructure"
    priority = 100
    action   = "Allow"

    rule {
      name                  = "allow-dns-udp-tcp"
      protocols             = ["UDP", "TCP"]
      source_addresses      = [var.spoke_dev_cidr, var.spoke_prod_cidr]
      destination_addresses = ["168.63.129.16", var.hub_cidr]
      destination_ports     = ["53"]
    }

    rule {
      name                  = "allow-ntp-time-sync"
      protocols             = ["UDP"]
      source_addresses      = [var.spoke_dev_cidr, var.spoke_prod_cidr]
      destination_addresses = ["*"]
      destination_ports     = ["123"]
    }

    rule {
      name                  = "allow-prod-to-onprem-sql"
      protocols             = ["TCP"]
      source_addresses      = [var.spoke_prod_cidr]
      destination_addresses = var.onprem_cidrs
      destination_ports     = ["1433", "443"]
    }

    rule {
      name                  = "deny-dev-to-prod-lateral"
      protocols             = ["Any"]
      source_addresses      = [var.spoke_dev_cidr]
      destination_addresses = [var.spoke_prod_cidr]
      destination_ports     = ["*"]
    }
  }

  application_rule_collection {
    name     = "arc-curated-internet-egress"
    priority = 200
    action   = "Allow"

    rule {
      name = "allow-azure-platform-and-patching"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses = [var.spoke_dev_cidr, var.spoke_prod_cidr]
      destination_fqdns = [
        "*.microsoft.com",
        "*.windowsupdate.com",
        "*.ubuntu.com",
        "mcr.microsoft.com",
        "*.data.mcr.microsoft.com",
        "login.microsoftonline.com"
      ]
    }

    rule {
      name = "allow-package-registries-dev"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses = [var.spoke_dev_cidr]
      destination_fqdns = [
        "registry.npmjs.org",
        "pypi.org",
        "files.pythonhosted.org",
        "github.com",
        "*.githubusercontent.com"
      ]
    }
  }
}

resource "azurerm_firewall" "hub" {
  name                = "afw-${var.environment_prefix}-hub-01"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Premium"
  firewall_policy_id  = azurerm_firewall_policy.hub.id
  zones               = ["1", "2", "3"]
  tags                = var.tags

  ip_configuration {
    name                 = "azfw-ipconfig"
    subnet_id            = var.firewall_subnet_id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }

  depends_on = [azurerm_firewall_policy_rule_collection_group.hub_security]
}
