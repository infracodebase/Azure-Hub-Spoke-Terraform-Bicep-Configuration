// Azure Hub & Spoke Network Architecture - Main Template
targetScope = 'subscription'

@description('The Azure region where resources will be deployed')
param location string = 'eastus'

@description('Environment name (prod, dev, staging)')
@allowed(['prod', 'dev', 'staging'])
param environment string = 'dev'

@description('Administrator username for virtual machines')
@secure()
param adminUsername string = 'azureuser'

@description('Administrator password for virtual machines')
@minLength(12)
@secure()
param adminPassword string

@description('IP ranges allowed to access the bastion host')
param allowedIpRanges array = [
  '10.0.0.0/8'
  '172.16.0.0/12'
  '192.168.0.0/16'
]

@description('Tags to apply to all resources')
param tags object = {
  Environment: 'Development'
  Project: 'HubSpoke'
  Owner: 'Infrastructure Team'
  ManagedBy: 'Bicep'
}

// Variables
var prefix = '${environment}-hubspoke'
var resourceGroupName = '${prefix}-rg'

// Common tags
var commonTags = union(tags, {
  ManagedBy: 'Bicep'
  CreatedOn: utcNow('yyyy-MM-dd')
})

// Network configuration
var networkConfig = {
  hub: {
    addressSpace: ['10.0.0.0/16']
    subnets: {
      bastion: {
        name: 'AzureBastionSubnet'
        addressPrefix: '10.0.1.0/24'
      }
      firewall: {
        name: 'AzureFirewallSubnet'
        addressPrefix: '10.0.2.0/24'
      }
      gateway: {
        name: 'GatewaySubnet'
        addressPrefix: '10.0.3.0/24'
      }
      management: {
        name: 'ManagementSubnet'
        addressPrefix: '10.0.4.0/24'
      }
    }
  }
  spokes: {
    prodSpoke1: {
      addressSpace: ['10.1.0.0/16']
      defaultSubnet: '10.1.1.0/24'
    }
    prodSpoke2: {
      addressSpace: ['10.2.0.0/16']
      defaultSubnet: '10.2.1.0/24'
    }
    nonprodSpoke1: {
      addressSpace: ['10.3.0.0/16']
      defaultSubnet: '10.3.1.0/24'
    }
    nonprodSpoke2: {
      addressSpace: ['10.4.0.0/16']
      defaultSubnet: '10.4.1.0/24'
    }
  }
}

// Create Resource Group
resource rg 'Microsoft.Resources/resourceGroups@2023-07-01' = {
  name: resourceGroupName
  location: location
  tags: commonTags
}

// Deploy Network Infrastructure
module network 'modules/network.bicep' = {
  name: 'networkDeployment'
  scope: rg
  params: {
    location: location
    prefix: prefix
    networkConfig: networkConfig
    tags: commonTags
  }
}

// Deploy Security Infrastructure
module security 'modules/security.bicep' = {
  name: 'securityDeployment'
  scope: rg
  params: {
    location: location
    prefix: prefix
    allowedIpRanges: allowedIpRanges
    tags: commonTags
  }
}

// Deploy Hub Infrastructure
module hub 'modules/hub.bicep' = {
  name: 'hubDeployment'
  scope: rg
  params: {
    location: location
    prefix: prefix
    hubVnetId: network.outputs.hubVnetId
    bastionSubnetId: network.outputs.bastionSubnetId
    firewallSubnetId: network.outputs.firewallSubnetId
    gatewaySubnetId: network.outputs.gatewaySubnetId
    managementSubnetId: network.outputs.managementSubnetId
    managementNsgId: security.outputs.hubManagementNsgId
    logAnalyticsWorkspaceId: monitoring.outputs.logAnalyticsWorkspaceId
    tags: commonTags
  }
}

// Deploy Monitoring Infrastructure
module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoringDeployment'
  scope: rg
  params: {
    location: location
    prefix: prefix
    tags: commonTags
  }
}

// Deploy Virtual Machines
module virtualMachines 'modules/virtual-machines.bicep' = {
  name: 'vmDeployment'
  scope: rg
  params: {
    location: location
    prefix: prefix
    adminUsername: adminUsername
    adminPassword: adminPassword
    networkConfig: networkConfig
    spokeSubnetIds: network.outputs.spokeSubnetIds
    spokeNsgId: security.outputs.spokeDefaultNsgId
    firewallPrivateIp: hub.outputs.firewallPrivateIp
    tags: commonTags
  }
}

// Deploy VNet Peering
module peering 'modules/peering.bicep' = {
  name: 'peeringDeployment'
  scope: rg
  params: {
    hubVnetId: network.outputs.hubVnetId
    spokeVnetIds: network.outputs.spokeVnetIds
    vpnGatewayId: hub.outputs.vpnGatewayId
  }
  dependsOn: [
    hub
  ]
}

// Outputs
output resourceGroupName string = rg.name
output hubVnetId string = network.outputs.hubVnetId
output spokeVnetIds object = network.outputs.spokeVnetIds
output azureFirewallPublicIp string = hub.outputs.firewallPublicIp
output bastionFqdn string = hub.outputs.bastionFqdn
output vpnGatewayPublicIp string = hub.outputs.vpnGatewayPublicIp
output logAnalyticsWorkspaceId string = monitoring.outputs.logAnalyticsWorkspaceId
output azurePortalUrl string = 'https://portal.azure.com/#@/resource/subscriptions/${subscription().subscriptionId}/resourceGroups/${rg.name}'