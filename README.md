# Azure Hub & Spoke Network Architecture

This Terraform configuration deploys a secure Azure Hub & Spoke network topology with Azure Virtual Network Manager components.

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

- **Security Features**:
  - Network Security Groups with restrictive rules
  - Force tunneling through Azure Firewall
  - No direct internet access from spoke networks
  - Comprehensive logging and monitoring

## Prerequisites

- Azure subscription
- Terraform >= 1.0
- Azure CLI (authenticated)

## Deployment

1. **Clone and Configure**:
   ```bash
   git clone <repository>
   cd azure-hub-spoke
   ```

2. **Set Variables**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Deploy Infrastructure**:
   ```bash
   terraform init
   terraform validate
   terraform plan
   terraform apply
   ```

## Configuration

### Required Variables

- `admin_password`: VM administrator password (minimum 12 characters)
- `location`: Azure region for deployment
- `environment`: Environment name (prod, dev, staging)

### Optional Variables

- `admin_username`: VM administrator username (default: azureuser)
- `allowed_ip_ranges`: IP ranges for NSG rules
- `tags`: Resource tags

## Security Features

1. **Network Segmentation**: Spoke networks are isolated with controlled connectivity
2. **Force Tunneling**: All internet traffic routed through Azure Firewall
3. **Secure Access**: Azure Bastion provides secure VM access without public IPs
4. **Monitoring**: Comprehensive logging to Log Analytics workspace
5. **Encryption**: Premium storage for production VMs

## Post-Deployment

1. **Access VMs**: Use Azure Bastion from the Azure portal
2. **Configure VPN**: Update gateway.tf with actual on-premises details
3. **Customize Firewall Rules**: Modify firewall.tf for specific requirements
4. **Monitor**: Check Log Analytics workspace for insights

## Estimated Costs

- VPN Gateway (VpnGw2AZ): ~$370/month
- Azure Firewall: ~$1,300/month
- Azure Bastion (Standard): ~$190/month
- Virtual Machines: Varies by size and usage

## Cleanup

```bash
terraform destroy
```

**Note**: This will permanently delete all resources. Ensure you have backups if needed.