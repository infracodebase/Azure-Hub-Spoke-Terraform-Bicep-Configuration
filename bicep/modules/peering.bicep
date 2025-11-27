// VNet Peering Module
param hubVnetId string
param spokeVnetIds object
param vpnGatewayId string

// Hub to Production Spoke 1 Peering
resource hubToProdSpoke1 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', hubVnetId)[8]}/hub-to-prod-spoke1'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: spokeVnetIds.prodSpoke1
    }
  }
}

resource prodSpoke1ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', spokeVnetIds.prodSpoke1)[8]}/prod-spoke1-to-hub'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: true
    remoteVirtualNetwork: {
      id: hubVnetId
    }
  }
  dependsOn: [
    hubToProdSpoke1
  ]
}

// Hub to Production Spoke 2 Peering
resource hubToProdSpoke2 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', hubVnetId)[8]}/hub-to-prod-spoke2'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: spokeVnetIds.prodSpoke2
    }
  }
}

resource prodSpoke2ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', spokeVnetIds.prodSpoke2)[8]}/prod-spoke2-to-hub'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: true
    remoteVirtualNetwork: {
      id: hubVnetId
    }
  }
  dependsOn: [
    hubToProdSpoke2
  ]
}

// Hub to Non-Production Spoke 1 Peering
resource hubToNonprodSpoke1 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', hubVnetId)[8]}/hub-to-nonprod-spoke1'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: spokeVnetIds.nonprodSpoke1
    }
  }
}

resource nonprodSpoke1ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', spokeVnetIds.nonprodSpoke1)[8]}/nonprod-spoke1-to-hub'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: true
    remoteVirtualNetwork: {
      id: hubVnetId
    }
  }
  dependsOn: [
    hubToNonprodSpoke1
  ]
}

// Hub to Non-Production Spoke 2 Peering
resource hubToNonprodSpoke2 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', hubVnetId)[8]}/hub-to-nonprod-spoke2'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: spokeVnetIds.nonprodSpoke2
    }
  }
}

resource nonprodSpoke2ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  name: '${split('/', spokeVnetIds.nonprodSpoke2)[8]}/nonprod-spoke2-to-hub'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: true
    remoteVirtualNetwork: {
      id: hubVnetId
    }
  }
  dependsOn: [
    hubToNonprodSpoke2
  ]
}