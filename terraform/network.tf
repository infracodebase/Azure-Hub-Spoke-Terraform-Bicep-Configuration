# Hub Virtual Network
resource "azurerm_virtual_network" "hub" {
  name                = "${local.prefix}-hub-vnet"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  address_space       = local.hub_vnet_address_space
  tags                = local.all_tags
}

# Hub Subnets
resource "azurerm_subnet" "hub_bastion" {
  name                 = local.hub_subnets.bastion.name
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = local.hub_subnets.bastion.address_prefixes
}

resource "azurerm_subnet" "hub_firewall" {
  name                 = local.hub_subnets.firewall.name
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = local.hub_subnets.firewall.address_prefixes
}

resource "azurerm_subnet" "hub_gateway" {
  name                 = local.hub_subnets.gateway.name
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = local.hub_subnets.gateway.address_prefixes
}

resource "azurerm_subnet" "hub_management" {
  name                 = local.hub_subnets.management.name
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = local.hub_subnets.management.address_prefixes
}

# Spoke Virtual Networks
resource "azurerm_virtual_network" "prod_spoke1" {
  name                = "${local.prefix}-prod-spoke1-vnet"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  address_space       = local.prod_spoke1_address_space
  tags                = local.all_tags
}

resource "azurerm_virtual_network" "prod_spoke2" {
  name                = "${local.prefix}-prod-spoke2-vnet"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  address_space       = local.prod_spoke2_address_space
  tags                = local.all_tags
}

resource "azurerm_virtual_network" "nonprod_spoke1" {
  name                = "${local.prefix}-nonprod-spoke1-vnet"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  address_space       = local.nonprod_spoke1_address_space
  tags                = local.all_tags
}

resource "azurerm_virtual_network" "nonprod_spoke2" {
  name                = "${local.prefix}-nonprod-spoke2-vnet"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  address_space       = local.nonprod_spoke2_address_space
  tags                = local.all_tags
}

# Spoke Subnets
resource "azurerm_subnet" "prod_spoke1_default" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.prod_spoke1.name
  address_prefixes     = ["10.1.1.0/24"]
}

resource "azurerm_subnet" "prod_spoke2_default" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.prod_spoke2.name
  address_prefixes     = ["10.2.1.0/24"]
}

resource "azurerm_subnet" "nonprod_spoke1_default" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.nonprod_spoke1.name
  address_prefixes     = ["10.3.1.0/24"]
}

resource "azurerm_subnet" "nonprod_spoke2_default" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.hub_spoke.name
  virtual_network_name = azurerm_virtual_network.nonprod_spoke2.name
  address_prefixes     = ["10.4.1.0/24"]
}

# NSG Associations
resource "azurerm_subnet_network_security_group_association" "hub_management" {
  subnet_id                 = azurerm_subnet.hub_management.id
  network_security_group_id = azurerm_network_security_group.hub_management.id
}

resource "azurerm_subnet_network_security_group_association" "prod_spoke1_default" {
  subnet_id                 = azurerm_subnet.prod_spoke1_default.id
  network_security_group_id = azurerm_network_security_group.spoke_default.id
}

resource "azurerm_subnet_network_security_group_association" "prod_spoke2_default" {
  subnet_id                 = azurerm_subnet.prod_spoke2_default.id
  network_security_group_id = azurerm_network_security_group.spoke_default.id
}

resource "azurerm_subnet_network_security_group_association" "nonprod_spoke1_default" {
  subnet_id                 = azurerm_subnet.nonprod_spoke1_default.id
  network_security_group_id = azurerm_network_security_group.spoke_default.id
}

resource "azurerm_subnet_network_security_group_association" "nonprod_spoke2_default" {
  subnet_id                 = azurerm_subnet.nonprod_spoke2_default.id
  network_security_group_id = azurerm_network_security_group.spoke_default.id
}