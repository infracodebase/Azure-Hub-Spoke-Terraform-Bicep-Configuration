// Hub Infrastructure Module
param location string
param prefix string
param hubVnetId string
param bastionSubnetId string
param firewallSubnetId string
param gatewaySubnetId string
param managementSubnetId string
param managementNsgId string
param logAnalyticsWorkspaceId string
param tags object

// Public IPs
resource bastionPublicIp 'Microsoft.Network/publicIPAddresses@2023-09-01' = {
  name: '${prefix}-bastion-pip'
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: ['1', '2', '3']
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
    idleTimeoutInMinutes: 4
    dnsSettings: {
      domainNameLabel: '${prefix}-bastion-${uniqueString(resourceGroup().id)}'
    }
  }
}

resource firewallPublicIp 'Microsoft.Network/publicIPAddresses@2023-09-01' = {
  name: '${prefix}-firewall-pip'
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: ['1', '2', '3']
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
    idleTimeoutInMinutes: 4
    dnsSettings: {
      domainNameLabel: '${prefix}-firewall-${uniqueString(resourceGroup().id)}'
    }
  }
}

resource vpnGatewayPublicIp 'Microsoft.Network/publicIPAddresses@2023-09-01' = {
  name: '${prefix}-vpn-gateway-pip'
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: ['1', '2', '3']
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
    idleTimeoutInMinutes: 4
    dnsSettings: {
      domainNameLabel: '${prefix}-vpn-gateway-${uniqueString(resourceGroup().id)}'
    }
  }
}

// Azure Bastion
resource bastionHost 'Microsoft.Network/bastionHosts@2023-09-01' = {
  name: '${prefix}-bastion'
  location: location
  tags: tags
  sku: {
    name: 'Standard'
  }
  properties: {
    dnsName: '${prefix}-bastion-${uniqueString(resourceGroup().id)}.bastion.azure.com'
    enableCopyPaste: true
    enableFileCopy: true
    enableIpConnect: false
    enableShareableLink: false
    enableTunneling: false
    ipConfigurations: [
      {
        name: 'IpConf'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: bastionPublicIp.id
          }
          subnet: {
            id: bastionSubnetId
          }
        }
      }
    ]
  }
}

// Firewall Policy
resource firewallPolicy 'Microsoft.Network/firewallPolicies@2023-09-01' = {
  name: '${prefix}-firewall-policy'
  location: location
  tags: tags
  properties: {
    sku: {
      tier: 'Standard'
    }
    threatIntelMode: 'Alert'
    intrusionDetection: {
      mode: 'Alert'
    }
    dnsSettings: {
      servers: ['168.63.129.16']
      enableProxy: true
    }
  }
}

// Network Rules Collection Group
resource networkRules 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2023-09-01' = {
  parent: firewallPolicy
  name: 'DefaultNetworkRuleCollectionGroup'
  properties: {
    priority: 200
    ruleCollections: [
      {
        name: 'AllowVnetToVnet'
        priority: 1000
        action: {
          type: 'Allow'
        }
        rules: [
          {
            name: 'AllowSpokeToSpoke'
            ruleType: 'NetworkRule'
            ipProtocols: ['Any']
            sourceAddresses: ['10.0.0.0/8']
            destinationAddresses: ['10.0.0.0/8']
            destinationPorts: ['*']
          }
          {
            name: 'AllowDNS'
            ruleType: 'NetworkRule'
            ipProtocols: ['UDP']
            sourceAddresses: ['10.0.0.0/8']
            destinationAddresses: ['168.63.129.16']
            destinationPorts: ['53']
          }
          {
            name: 'AllowNTP'
            ruleType: 'NetworkRule'
            ipProtocols: ['UDP']
            sourceAddresses: ['10.0.0.0/8']
            destinationAddresses: ['*']
            destinationPorts: ['123']
          }
        ]
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
      }
    ]
  }
}

// Application Rules Collection Group
resource applicationRules 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2023-09-01' = {
  parent: firewallPolicy
  name: 'DefaultApplicationRuleCollectionGroup'
  properties: {
    priority: 300
    ruleCollections: [
      {
        name: 'AllowBasicWeb'
        priority: 1000
        action: {
          type: 'Allow'
        }
        rules: [
          {
            name: 'AllowWindowsUpdate'
            ruleType: 'ApplicationRule'
            protocols: [
              {
                protocolType: 'Https'
                port: 443
              }
            ]
            sourceAddresses: ['10.0.0.0/8']
            targetFqdns: [
              '*.windowsupdate.microsoft.com'
              '*.update.microsoft.com'
              '*.microsoft.com'
              '*.azure.com'
            ]
          }
          {
            name: 'AllowLinuxUpdate'
            ruleType: 'ApplicationRule'
            protocols: [
              {
                protocolType: 'Https'
                port: 443
              }
            ]
            sourceAddresses: ['10.0.0.0/8']
            targetFqdns: [
              '*.ubuntu.com'
              '*.canonical.com'
              'security.ubuntu.com'
              'archive.ubuntu.com'
            ]
          }
        ]
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
      }
    ]
  }
  dependsOn: [
    networkRules
  ]
}

// Azure Firewall
resource azureFirewall 'Microsoft.Network/azureFirewalls@2023-09-01' = {
  name: '${prefix}-firewall'
  location: location
  tags: tags
  zones: ['1', '2', '3']
  properties: {
    sku: {
      name: 'AZFW_VNet'
      tier: 'Standard'
    }
    firewallPolicy: {
      id: firewallPolicy.id
    }
    ipConfigurations: [
      {
        name: 'AzureFirewallIpConfiguration'
        properties: {
          publicIPAddress: {
            id: firewallPublicIp.id
          }
          subnet: {
            id: firewallSubnetId
          }
        }
      }
    ]
    threatIntelMode: 'Alert'
  }
  dependsOn: [
    applicationRules
  ]
}

// Local Network Gateway
resource localNetworkGateway 'Microsoft.Network/localNetworkGateways@2023-09-01' = {
  name: '${prefix}-cross-premises-lng'
  location: location
  tags: tags
  properties: {
    gatewayIpAddress: '203.0.113.1' // Replace with actual on-premises public IP
    localNetworkAddressSpace: {
      addressPrefixes: ['192.168.0.0/16']
    }
  }
}

// VPN Gateway
resource vpnGateway 'Microsoft.Network/virtualNetworkGateways@2023-09-01' = {
  name: '${prefix}-vpn-gateway'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'vnetGatewayConfig'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: gatewaySubnetId
          }
          publicIPAddress: {
            id: vpnGatewayPublicIp.id
          }
        }
      }
    ]
    sku: {
      name: 'VpnGw2AZ'
      tier: 'VpnGw2AZ'
    }
    gatewayType: 'Vpn'
    vpnType: 'RouteBased'
    enableBgp: false
    activeActive: false
    vpnClientConfiguration: null
  }
}

// Route Table for Spoke Networks
resource spokeRouteTable 'Microsoft.Network/routeTables@2023-09-01' = {
  name: '${prefix}-spoke-route-table'
  location: location
  tags: tags
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        name: 'DefaultToFirewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopType: 'VirtualAppliance'
          nextHopIpAddress: azureFirewall.properties.ipConfigurations[0].properties.privateIPAddress
        }
      }
      {
        name: 'LocalVnetDirect'
        properties: {
          addressPrefix: '10.0.0.0/8'
          nextHopType: 'VnetLocal'
        }
      }
    ]
  }
}

// NSG Association for Management Subnet
resource managementSubnetNsgAssociation 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  name: '${split('/', managementSubnetId)[8]}/${split('/', managementSubnetId)[10]}'
  properties: {
    addressPrefix: '10.0.4.0/24' // This should match your management subnet
    networkSecurityGroup: {
      id: managementNsgId
    }
  }
}

// Diagnostic Settings
resource firewallDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: azureFirewall
  name: 'firewall-diagnostics'
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        category: 'AzureFirewallApplicationRule'
        enabled: true
      }
      {
        category: 'AzureFirewallNetworkRule'
        enabled: true
      }
      {
        category: 'AzureFirewallDnsProxy'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

resource bastionDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: bastionHost
  name: 'bastion-diagnostics'
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        category: 'BastionAuditLogs'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

resource vpnGatewayDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: vpnGateway
  name: 'vpn-gateway-diagnostics'
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        category: 'GatewayDiagnosticLog'
        enabled: true
      }
      {
        category: 'TunnelDiagnosticLog'
        enabled: true
      }
      {
        category: 'RouteDiagnosticLog'
        enabled: true
      }
      {
        category: 'IKEDiagnosticLog'
        enabled: true
      }
      {
        category: 'P2SDiagnosticLog'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

// Outputs
output firewallPrivateIp string = azureFirewall.properties.ipConfigurations[0].properties.privateIPAddress
output firewallPublicIp string = firewallPublicIp.properties.ipAddress
output bastionFqdn string = bastionHost.properties.dnsName
output vpnGatewayPublicIp string = vpnGatewayPublicIp.properties.ipAddress
output vpnGatewayId string = vpnGateway.id
output spokeRouteTableId string = spokeRouteTable.id