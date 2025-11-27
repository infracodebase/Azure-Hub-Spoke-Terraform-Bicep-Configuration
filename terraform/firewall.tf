# Public IP for Azure Firewall
resource "azurerm_public_ip" "firewall" {
  name                = "${local.prefix}-firewall-pip"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = local.all_tags
}

# Firewall Policy
resource "azurerm_firewall_policy" "main" {
  name                = "${local.prefix}-firewall-policy"
  resource_group_name = azurerm_resource_group.hub_spoke.name
  location            = azurerm_resource_group.hub_spoke.location
  sku                 = "Standard"

  base_policy_id = null

  dns {
    proxy_enabled = true
    servers       = ["168.63.129.16"] # Azure DNS
  }

  threat_intelligence_mode = "Alert"

  intrusion_detection {
    mode = "Alert"
  }

  tags = local.all_tags
}

# Network Rule Collection Group
resource "azurerm_firewall_policy_rule_collection_group" "network_rules" {
  name               = "DefaultNetworkRuleCollectionGroup"
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = 200

  network_rule_collection {
    name     = "AllowVnetToVnet"
    priority = 1000
    action   = "Allow"

    rule {
      name                  = "AllowSpokeToSpoke"
      protocols             = ["Any"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["10.0.0.0/8"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "AllowDNS"
      protocols             = ["UDP"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["168.63.129.16"]
      destination_ports     = ["53"]
    }

    rule {
      name                  = "AllowNTP"
      protocols             = ["UDP"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["*"]
      destination_ports     = ["123"]
    }
  }
}

# Application Rule Collection Group
resource "azurerm_firewall_policy_rule_collection_group" "application_rules" {
  name               = "DefaultApplicationRuleCollectionGroup"
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = 300

  application_rule_collection {
    name     = "AllowBasicWeb"
    priority = 1000
    action   = "Allow"

    rule {
      name = "AllowWindowsUpdate"

      protocols {
        type = "Https"
        port = 443
      }

      source_addresses = ["10.0.0.0/8"]

      destination_fqdns = [
        "*.windowsupdate.microsoft.com",
        "*.update.microsoft.com",
        "*.microsoft.com",
        "*.azure.com"
      ]
    }

    rule {
      name = "AllowLinuxUpdate"

      protocols {
        type = "Https"
        port = 443
      }

      source_addresses = ["10.0.0.0/8"]

      destination_fqdns = [
        "*.ubuntu.com",
        "*.canonical.com",
        "security.ubuntu.com",
        "archive.ubuntu.com"
      ]
    }
  }
}

# Azure Firewall
resource "azurerm_firewall" "main" {
  name                = "${local.prefix}-firewall"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"
  firewall_policy_id  = azurerm_firewall_policy.main.id
  zones               = ["1", "2", "3"]

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.hub_firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }

  tags = local.all_tags
}