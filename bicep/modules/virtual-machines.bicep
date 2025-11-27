// Virtual Machines Module
param location string
param prefix string
param adminUsername string
@secure()
param adminPassword string
param networkConfig object
param spokeSubnetIds object
param spokeNsgId string
param firewallPrivateIp string
param tags object

// Generate SSH Key
resource sshKey 'Microsoft.Compute/sshPublicKeys@2023-09-01' = {
  name: '${prefix}-ssh-key'
  location: location
  tags: tags
  properties: {
    publicKey: 'ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC+wWK73dCr+jgQOAxNsHAnNNNMEMWOHYEccp6wJm2gotpr9katuF/ZAdou5AaW1C61slRkHRkpRRX9FA9CYBiitZgvCCz+3nWNN7l/Up54Zps/pHWGZLHNJZRYyAB6j5yVLMVHIHriY49d/GZTZVNB8GoJv9Gakwrm+dFNdjlOcKU='
  }
}

// Network Interfaces for Production Spoke 1 VMs
resource prodSpoke1Nics 'Microsoft.Network/networkInterfaces@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-prod-spoke1-vm${i + 1}-nic'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'internal'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: spokeSubnetIds.prodSpoke1Default
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: spokeNsgId
    }
  }
}]

// Network Interfaces for Production Spoke 2 VMs
resource prodSpoke2Nics 'Microsoft.Network/networkInterfaces@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-prod-spoke2-vm${i + 1}-nic'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'internal'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: spokeSubnetIds.prodSpoke2Default
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: spokeNsgId
    }
  }
}]

// Network Interfaces for Non-Production Spoke 1 VMs
resource nonprodSpoke1Nics 'Microsoft.Network/networkInterfaces@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-nonprod-spoke1-vm${i + 1}-nic'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'internal'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: spokeSubnetIds.nonprodSpoke1Default
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: spokeNsgId
    }
  }
}]

// Network Interfaces for Non-Production Spoke 2 VMs
resource nonprodSpoke2Nics 'Microsoft.Network/networkInterfaces@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-nonprod-spoke2-vm${i + 1}-nic'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'internal'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: spokeSubnetIds.nonprodSpoke2Default
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: spokeNsgId
    }
  }
}]

// Virtual Machines for Production Spoke 1
resource prodSpoke1Vms 'Microsoft.Compute/virtualMachines@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-prod-spoke1-vm${i + 1}'
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B2s'
    }
    osProfile: {
      computerName: '${prefix}-prod-spoke1-vm${i + 1}'
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: {
        disablePasswordAuthentication: false
        patchSettings: {
          patchMode: 'AutomaticByPlatform'
          assessmentMode: 'AutomaticByPlatform'
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        name: '${prefix}-prod-spoke1-vm${i + 1}-osdisk'
        caching: 'ReadWrite'
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Premium_LRS'
        }
        diskSizeGB: 30
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: prodSpoke1Nics[i].id
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
  }
}]

// Virtual Machines for Production Spoke 2
resource prodSpoke2Vms 'Microsoft.Compute/virtualMachines@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-prod-spoke2-vm${i + 1}'
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B2s'
    }
    osProfile: {
      computerName: '${prefix}-prod-spoke2-vm${i + 1}'
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: {
        disablePasswordAuthentication: false
        patchSettings: {
          patchMode: 'AutomaticByPlatform'
          assessmentMode: 'AutomaticByPlatform'
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        name: '${prefix}-prod-spoke2-vm${i + 1}-osdisk'
        caching: 'ReadWrite'
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Premium_LRS'
        }
        diskSizeGB: 30
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: prodSpoke2Nics[i].id
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
  }
}]

// Virtual Machines for Non-Production Spoke 1
resource nonprodSpoke1Vms 'Microsoft.Compute/virtualMachines@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-nonprod-spoke1-vm${i + 1}'
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
    }
    osProfile: {
      computerName: '${prefix}-nonprod-spoke1-vm${i + 1}'
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: {
        disablePasswordAuthentication: false
        patchSettings: {
          patchMode: 'AutomaticByPlatform'
          assessmentMode: 'AutomaticByPlatform'
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        name: '${prefix}-nonprod-spoke1-vm${i + 1}-osdisk'
        caching: 'ReadWrite'
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
        diskSizeGB: 30
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nonprodSpoke1Nics[i].id
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
  }
}]

// Virtual Machines for Non-Production Spoke 2
resource nonprodSpoke2Vms 'Microsoft.Compute/virtualMachines@2023-09-01' = [for i in range(0, 3): {
  name: '${prefix}-nonprod-spoke2-vm${i + 1}'
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
    }
    osProfile: {
      computerName: '${prefix}-nonprod-spoke2-vm${i + 1}'
      adminUsername: adminUsername
      adminPassword: adminPassword
      linuxConfiguration: {
        disablePasswordAuthentication: false
        patchSettings: {
          patchMode: 'AutomaticByPlatform'
          assessmentMode: 'AutomaticByPlatform'
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        name: '${prefix}-nonprod-spoke2-vm${i + 1}-osdisk'
        caching: 'ReadWrite'
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
        diskSizeGB: 30
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nonprodSpoke2Nics[i].id
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
  }
}]

// Outputs
output vmPrivateIps object = {
  prodSpoke1Vms: [for i in range(0, 3): prodSpoke1Nics[i].properties.ipConfigurations[0].properties.privateIPAddress]
  prodSpoke2Vms: [for i in range(0, 3): prodSpoke2Nics[i].properties.ipConfigurations[0].properties.privateIPAddress]
  nonprodSpoke1Vms: [for i in range(0, 3): nonprodSpoke1Nics[i].properties.ipConfigurations[0].properties.privateIPAddress]
  nonprodSpoke2Vms: [for i in range(0, 3): nonprodSpoke2Nics[i].properties.ipConfigurations[0].properties.privateIPAddress]
}