# Public IP for VPN Gateway
resource "azurerm_public_ip" "vpn_gateway" {
  name                = "${local.prefix}-vpn-gateway-pip"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = local.common_tags
}

# Local Network Gateway (for cross-premises connectivity)
resource "azurerm_local_network_gateway" "cross_premises" {
  name                = "${local.prefix}-cross-premises-lng"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  gateway_address     = var.cross_premises_gateway_ip
  address_space       = local.cross_premises_address_space

  tags = local.all_tags
}

# VPN Gateway
resource "azurerm_virtual_network_gateway" "vpn_gateway" {
  name                = "${local.prefix}-vpn-gateway"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name

  type     = "Vpn"
  vpn_type = "RouteBased"

  active_active = false
  enable_bgp    = false
  sku           = "VpnGw2AZ"
  generation    = "Generation2"

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.vpn_gateway.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.hub_gateway.id
  }

  tags = local.all_tags
}

# VPN Connection (commented out - requires actual on-premises configuration)
/*
resource "azurerm_virtual_network_gateway_connection" "cross_premises" {
  name                = "${local.prefix}-cross-premises-connection"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name

  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.vpn_gateway.id
  local_network_gateway_id   = azurerm_local_network_gateway.cross_premises.id

  shared_key = "YourSharedKeyHere" # Replace with actual shared key

  tags = local.all_tags
}
*/