# Azure Hub & Spoke Network Architecture - Bicep Templates

This repository contains Bicep templates for deploying a secure Azure Hub & Spoke network topology with Azure Virtual Network Manager components.

## Architecture Overview

The deployed infrastructure includes:

- **Hub Virtual Network**: Central connectivity point with shared services
  - Azure Bastion for secure VM access
  - Azure Firewall for network security and traffic inspection
  - VPN Gateway for cross-premises connectivity
  - Management subnet for administrative tasks

- **Spoke Virtual Networks**: Workload-specific networks
  - 2 Production spoke networks
  - 2 Non-production spoke networks
  - Each with virtual machines and isolated subnets

## File Structure

```
bicep/
├── main.bicep                      # Main template
├── main.parameters.json            # Parameters file
├── modules/
│   ├── network.bicep               # Network infrastructure
│   ├── security.bicep              # Security groups
│   ├── monitoring.bicep            # Log Analytics & monitoring
│   ├── hub.bicep                   # Hub services (Bastion, Firewall, Gateway)
│   ├── virtual-machines.bicep      # Virtual machines
│   └── peering.bicep               # VNet peering
└── README.md                       # This file
```

## Prerequisites

- Azure subscription with appropriate permissions
- Azure CLI or PowerShell with Bicep extension
- Resource Group deployment permissions

## Deployment

### Using Azure CLI

1. **Login to Azure**:
   ```bash
   az login
   ```

2. **Set Subscription**:
   ```bash
   az account set --subscription "Your-Subscription-ID"
   ```

3. **Deploy at Subscription Scope**:
   ```bash
   az deployment sub create \
     --location eastus \
     --template-file bicep/main.bicep \
     --parameters bicep/main.parameters.json
   ```

### Using PowerShell

1. **Login to Azure**:
   ```powershell
   Connect-AzAccount
   ```

2. **Set Subscription**:
   ```powershell
   Set-AzContext -SubscriptionId "Your-Subscription-ID"
   ```

3. **Deploy at Subscription Scope**:
   ```powershell
   New-AzDeployment `
     -Location "East US" `
     -TemplateFile "bicep/main.bicep" `
     -TemplateParameterFile "bicep/main.parameters.json"
   ```

## Configuration

### Required Parameters

- `adminPassword`: VM administrator password (minimum 12 characters)
- `location`: Azure region for deployment
- `environment`: Environment name (prod, dev, staging)

### Optional Parameters

- `adminUsername`: VM administrator username (default: azureuser)
- `allowedIpRanges`: IP ranges for NSG rules
- `tags`: Resource tags

## Security Features

1. **Network Segmentation**: Spoke networks are isolated with controlled connectivity
2. **Force Tunneling**: All internet traffic routed through Azure Firewall
3. **Secure Access**: Azure Bastion provides secure VM access without public IPs
4. **Monitoring**: Comprehensive logging to Log Analytics workspace
5. **Encryption**: Premium storage for production VMs
6. **TrustedLaunch**: Enhanced security for virtual machines

## Estimated Monthly Costs (East US)

| Service | SKU/Size | Estimated Cost |
|---------|----------|----------------|
| VPN Gateway | VpnGw2AZ | ~$370 |
| Azure Firewall | Standard | ~$1,300 |
| Azure Bastion | Standard | ~$190 |
| Virtual Machines | 6x B2s + 6x B1s | ~$290 |
| Storage | Premium LRS | ~$50 |
| Log Analytics | Per GB | ~$25 |
| **Total** | | **~$2,225** |

*Costs are estimates and may vary based on usage and region*

## Post-Deployment Steps

1. **Access VMs**: Use Azure Bastion from the Azure portal
2. **Configure VPN**: Update hub.bicep with actual on-premises details
3. **Customize Firewall Rules**: Modify firewall rules for specific requirements
4. **Monitor**: Check Log Analytics workspace for insights
5. **Security Review**: Review NSG rules and firewall policies

## Cleanup

To remove all resources:

```bash
# Get the resource group name from deployment output
az group delete --name "dev-hubspoke-rg" --yes --no-wait
```

## Validation

The templates include:

- Parameter validation for environment values
- Minimum password length requirements
- Resource naming conventions
- Security configurations per Azure best practices
- Comprehensive tagging strategy

## Support

For issues or questions:
1. Check Azure Activity Log for deployment errors
2. Verify parameter values in main.parameters.json
3. Ensure sufficient Azure permissions
4. Review Azure quotas for the target region