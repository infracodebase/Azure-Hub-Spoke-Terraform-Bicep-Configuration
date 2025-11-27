// Network Infrastructure Module
param location string
param prefix string
param networkConfig object
param tags object

// Hub Virtual Network
resource hubVnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: '${prefix}-hub-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: networkConfig.hub.addressSpace
    }
    enableDdosProtection: false
  }
}

// Hub Subnets
resource bastionSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: hubVnet
  name: networkConfig.hub.subnets.bastion.name
  properties: {
    addressPrefix: networkConfig.hub.subnets.bastion.addressPrefix
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
}

resource firewallSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: hubVnet
  name: networkConfig.hub.subnets.firewall.name
  properties: {
    addressPrefix: networkConfig.hub.subnets.firewall.addressPrefix
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
  dependsOn: [
    bastionSubnet
  ]
}

resource gatewaySubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: hubVnet
  name: networkConfig.hub.subnets.gateway.name
  properties: {
    addressPrefix: networkConfig.hub.subnets.gateway.addressPrefix
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
  dependsOn: [
    firewallSubnet
  ]
}

resource managementSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: hubVnet
  name: networkConfig.hub.subnets.management.name
  properties: {
    addressPrefix: networkConfig.hub.subnets.management.addressPrefix
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
  dependsOn: [
    gatewaySubnet
  ]
}

// Spoke Virtual Networks
resource prodSpoke1Vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: '${prefix}-prod-spoke1-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: networkConfig.spokes.prodSpoke1.addressSpace
    }
    enableDdosProtection: false
  }
}

resource prodSpoke2Vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: '${prefix}-prod-spoke2-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: networkConfig.spokes.prodSpoke2.addressSpace
    }
    enableDdosProtection: false
  }
}

resource nonprodSpoke1Vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: '${prefix}-nonprod-spoke1-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: networkConfig.spokes.nonprodSpoke1.addressSpace
    }
    enableDdosProtection: false
  }
}

resource nonprodSpoke2Vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: '${prefix}-nonprod-spoke2-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: networkConfig.spokes.nonprodSpoke2.addressSpace
    }
    enableDdosProtection: false
  }
}

// Spoke Subnets
resource prodSpoke1DefaultSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: prodSpoke1Vnet
  name: 'default'
  properties: {
    addressPrefix: networkConfig.spokes.prodSpoke1.defaultSubnet
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
}

resource prodSpoke2DefaultSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: prodSpoke2Vnet
  name: 'default'
  properties: {
    addressPrefix: networkConfig.spokes.prodSpoke2.defaultSubnet
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
}

resource nonprodSpoke1DefaultSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: nonprodSpoke1Vnet
  name: 'default'
  properties: {
    addressPrefix: networkConfig.spokes.nonprodSpoke1.defaultSubnet
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
}

resource nonprodSpoke2DefaultSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: nonprodSpoke2Vnet
  name: 'default'
  properties: {
    addressPrefix: networkConfig.spokes.nonprodSpoke2.defaultSubnet
    privateEndpointNetworkPolicies: 'Disabled'
    privateLinkServiceNetworkPolicies: 'Disabled'
  }
}

// Network Watcher
resource networkWatcher 'Microsoft.Network/networkWatchers@2023-09-01' = {
  name: '${prefix}-network-watcher'
  location: location
  tags: tags
  properties: {}
}

// Outputs
output hubVnetId string = hubVnet.id
output hubVnetName string = hubVnet.name
output bastionSubnetId string = bastionSubnet.id
output firewallSubnetId string = firewallSubnet.id
output gatewaySubnetId string = gatewaySubnet.id
output managementSubnetId string = managementSubnet.id

output spokeVnetIds object = {
  prodSpoke1: prodSpoke1Vnet.id
  prodSpoke2: prodSpoke2Vnet.id
  nonprodSpoke1: nonprodSpoke1Vnet.id
  nonprodSpoke2: nonprodSpoke2Vnet.id
}

output spokeSubnetIds object = {
  prodSpoke1Default: prodSpoke1DefaultSubnet.id
  prodSpoke2Default: prodSpoke2DefaultSubnet.id
  nonprodSpoke1Default: nonprodSpoke1DefaultSubnet.id
  nonprodSpoke2Default: nonprodSpoke2DefaultSubnet.id
}