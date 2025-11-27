# Route Tables for Spoke Networks (Force tunneling through Azure Firewall)
resource "azurerm_route_table" "spoke_routes" {
  name                = "${local.prefix}-spoke-route-table"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name

  bgp_route_propagation_enabled = true

  route {
    name                   = "DefaultToFirewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.main.ip_configuration[0].private_ip_address
  }

  route {
    name           = "LocalVnetDirect"
    address_prefix = "10.0.0.0/8"
    next_hop_type  = "VnetLocal"
  }

  tags = local.all_tags
}

# Associate route table with spoke subnets
resource "azurerm_subnet_route_table_association" "prod_spoke1_default" {
  subnet_id      = azurerm_subnet.prod_spoke1_default.id
  route_table_id = azurerm_route_table.spoke_routes.id
}

resource "azurerm_subnet_route_table_association" "prod_spoke2_default" {
  subnet_id      = azurerm_subnet.prod_spoke2_default.id
  route_table_id = azurerm_route_table.spoke_routes.id
}

resource "azurerm_subnet_route_table_association" "nonprod_spoke1_default" {
  subnet_id      = azurerm_subnet.nonprod_spoke1_default.id
  route_table_id = azurerm_route_table.spoke_routes.id
}

resource "azurerm_subnet_route_table_association" "nonprod_spoke2_default" {
  subnet_id      = azurerm_subnet.nonprod_spoke2_default.id
  route_table_id = azurerm_route_table.spoke_routes.id
}