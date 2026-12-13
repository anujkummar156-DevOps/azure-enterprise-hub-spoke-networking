locals {
  prod_web_cidr  = cidrsubnet(var.spoke_prod_cidr, 8, 1)
  prod_app_cidr  = cidrsubnet(var.spoke_prod_cidr, 8, 2)
  prod_data_cidr = cidrsubnet(var.spoke_prod_cidr, 8, 3)
  prod_pe_cidr   = cidrsubnet(var.spoke_prod_cidr, 8, 4)
}

resource "azurerm_network_security_group" "prod_web" {
  name                = "nsg-${var.environment_prefix}-prod-web-01"
  location            = var.location
  resource_group_name = var.prod_rg_name
  tags                = merge(var.tags, { Environment = "Production", Tier = "Web" })

  security_rule {
    name                       = "Allow-HTTPS-From-Gateway-Or-FW"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["443", "8443"]
    source_address_prefixes    = concat([var.firewall_private_ip], var.onprem_cidrs)
    destination_address_prefix = local.prod_web_cidr
  }

  security_rule {
    name                       = "Deny-All-Inbound-Override"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "prod_app" {
  name                = "nsg-${var.environment_prefix}-prod-app-01"
  location            = var.location
  resource_group_name = var.prod_rg_name
  tags                = merge(var.tags, { Environment = "Production", Tier = "App" })

  security_rule {
    name                       = "Allow-Web-To-App-API"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["8080", "8443"]
    source_address_prefix      = local.prod_web_cidr
    destination_address_prefix = local.prod_app_cidr
  }

  security_rule {
    name                       = "Deny-Dev-Spoke-Lateral"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = var.spoke_dev_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-All-Inbound-Override"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "prod_data" {
  name                = "nsg-${var.environment_prefix}-prod-data-01"
  location            = var.location
  resource_group_name = var.prod_rg_name
  tags                = merge(var.tags, { Environment = "Production", Tier = "Data" })

  security_rule {
    name                       = "Allow-App-To-Data-SQL"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["1433", "5432"]
    source_address_prefix      = local.prod_app_cidr
    destination_address_prefix = local.prod_data_cidr
  }

  security_rule {
    name                       = "Deny-All-Inbound-Override"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "prod_pe" {
  name                = "nsg-${var.environment_prefix}-prod-pe-01"
  location            = var.location
  resource_group_name = var.prod_rg_name
  tags                = merge(var.tags, { Environment = "Production", Tier = "PrivateEndpoints" })

  security_rule {
    name                       = "Allow-Spoke-To-PrivateEndpoints"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["443", "1433"]
    source_address_prefixes    = [local.prod_app_cidr, local.prod_web_cidr]
    destination_address_prefix = local.prod_pe_cidr
  }
}

resource "azurerm_network_security_group" "dev_app" {
  name                = "nsg-${var.environment_prefix}-dev-app-01"
  location            = var.location
  resource_group_name = var.dev_rg_name
  tags                = merge(var.tags, { Environment = "Development", Tier = "App" })

  security_rule {
    name                       = "Allow-SSH-From-Bastion-Hub"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["22", "3389"]
    source_address_prefix      = "10.0.0.128/26"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "dev_pe" {
  name                = "nsg-${var.environment_prefix}-dev-pe-01"
  location            = var.location
  resource_group_name = var.dev_rg_name
  tags                = merge(var.tags, { Environment = "Development", Tier = "PrivateEndpoints" })
}
