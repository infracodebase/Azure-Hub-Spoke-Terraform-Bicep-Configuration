# Azure Hub & Spoke Network Architecture - Terraform

A secure, production-ready Azure Hub & Spoke network topology implemented in Terraform, following Azure Well-Architected Framework principles and security best practices.

## 🏗️ Architecture Overview

This implementation deploys a comprehensive hub and spoke network architecture with:

### Hub Components
- **Azure Virtual Network** (10.0.0.0/16) - Central connectivity hub
- **Azure Bastion** - Secure administrative access without VPN
- **Azure Firewall** - Network security and traffic inspection with forced tunneling
- **VPN Gateway** - Cross-premises connectivity (VpnGw2AZ)
- **Management Subnet** - Secure administrative operations

### Spoke Networks
- **Production Spoke 1** (10.1.0.0/16) - Production workloads
- **Production Spoke 2** (10.2.0.0/16) - Production workloads
- **Non-Production Spoke 1** (10.3.0.0/16) - Development/testing
- **Non-Production Spoke 2** (10.4.0.0/16) - Development/testing

### Security & Compliance Features
- **Azure Key Vault** - Centralized secrets management with RBAC
- **Microsoft Defender for Cloud** - Advanced threat protection
- **Network Security Groups** - Micro-segmentation and traffic filtering
- **Private Endpoints** - Secure PaaS connectivity
- **Log Analytics** - Comprehensive monitoring and compliance logging
- **Azure Policy** - Automated compliance enforcement

## 📁 File Organization

```
terraform/
├── terraform.tf              # Version constraints and required providers
├── providers.tf              # Provider configuration with security features
├── data.tf                   # Data sources for Azure configuration
├── variables.tf              # Input variables with comprehensive validation
├── locals.tf                 # Local values and naming conventions
├── main.tf                   # Core resources (RG, Log Analytics, NSGs)
├── network.tf                # VNet and subnet infrastructure
├── security.tf               # Security services (Key Vault, Defender, Storage)
├── peering.tf                # VNet peering configurations
├── firewall.tf               # Azure Firewall with policies
├── bastion.tf                # Azure Bastion configuration
├── gateway.tf                # VPN Gateway for hybrid connectivity
├── routing.tf                # Route tables and forced tunneling
├── virtual_machines.tf       # Virtual machines across spokes
├── monitoring.tf             # Monitoring and diagnostic settings
├── outputs.tf                # Output values for integration
├── terraform.tfvars.example  # Example configuration
└── README.md                 # This documentation
```

## 🚀 Quick Start

### Prerequisites
- [Terraform](https://terraform.io) >= 1.0
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) logged in
- Appropriate Azure subscription permissions

### Deployment

1. **Clone and Navigate**:
   ```bash
   cd terraform
   ```

2. **Configure Variables**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your specific values
   ```

3. **Initialize and Deploy**:
   ```bash
   terraform init
   terraform validate
   terraform plan -out=plan.tfplan
   terraform apply plan.tfplan
   ```

### Post-Deployment
- Access VMs via Azure Bastion in Azure Portal
- Configure VPN connection with your on-premises gateway
- Review Log Analytics workspace for monitoring data
- Check Azure Policy compliance dashboard

## 🔧 Configuration Options

### Core Variables
| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `location` | string | "East US" | Azure region for deployment |
| `environment` | string | "dev" | Environment name (prod/dev/staging) |
| `admin_username` | string | "azureuser" | VM administrator username |
| `admin_password` | string | "" | VM password (auto-generated if empty) |

### VM Configuration
| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `vm_size_prod` | string | "Standard_B2s" | Production VM size |
| `vm_size_nonprod` | string | "Standard_B1s" | Non-production VM size |

### Security Settings
| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `enable_defender` | bool | true | Enable Microsoft Defender for Cloud |
| `enable_private_endpoints` | bool | true | Enable private endpoints for PaaS |
| `allowed_ip_ranges` | list(string) | Private ranges | Allowed IP ranges for NSGs |
| `log_retention_days` | number | 30 | Log Analytics retention period |

### Network Configuration
| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `cross_premises_gateway_ip` | string | "203.0.113.1" | On-premises public IP |
| `cross_premises_address_space` | list(string) | ["192.168.0.0/16"] | On-premises networks |

## 🔒 Security Features

### Network Security
- **Zero Trust Network**: No VM has direct internet access
- **Force Tunneling**: All traffic inspected by Azure Firewall
- **Micro-segmentation**: Granular NSG rules per subnet
- **Private Connectivity**: Private endpoints for PaaS services

### Data Protection
- **Encryption at Rest**: All storage encrypted with customer-managed keys
- **Encryption in Transit**: TLS 1.2 minimum for all connections
- **Key Management**: Azure Key Vault for centralized secrets
- **Access Controls**: RBAC for granular permissions

### Monitoring & Compliance
- **Comprehensive Logging**: All resources log to Log Analytics
- **Security Monitoring**: Microsoft Defender for Cloud enabled
- **Policy Enforcement**: Azure Policy for automated compliance
- **Audit Trail**: Complete audit trail for all activities

## 💰 Cost Optimization

### Production Deployment (~$2,225/month)
- VPN Gateway (VpnGw2AZ): ~$370
- Azure Firewall (Standard): ~$1,300
- Azure Bastion (Standard): ~$190
- VMs (6x B2s + 6x B1s): ~$290
- Storage & Key Vault: ~$50
- Monitoring & Defender: ~$25

### Cost Reduction Strategies
1. **Non-Production**: Disable Defender, use smaller VMs
2. **Regional**: Consider lower-cost regions
3. **Reserved Instances**: Use reservations for VMs
4. **Automation**: Implement start/stop schedules

## 🛠️ Customization

### Adding New Spokes
1. Add VNet configuration in `network.tf`
2. Add peering configuration in `peering.tf`
3. Associate route table in `routing.tf`
4. Update monitoring in `monitoring.tf`

### Security Policies
1. Modify NSG rules in `main.tf`
2. Update firewall rules in `firewall.tf`
3. Adjust Key Vault policies in `security.tf`

### Monitoring
1. Add diagnostic settings in `monitoring.tf`
2. Configure alerts and dashboards
3. Set up Log Analytics queries

## 📋 Compliance & Standards

This implementation follows:
- **Azure Security Benchmark v3**
- **CIS Microsoft Azure Foundations Benchmark v1.3.0**
- **NIST Cybersecurity Framework**
- **Azure Well-Architected Framework**
- **OWASP Top 10 Infrastructure Security Risks**

Key compliance features:
- Automated security baseline enforcement
- Comprehensive audit logging
- Encryption requirements
- Access control policies
- Network segmentation

## 🔍 Troubleshooting

### Common Issues

1. **VPN Gateway Deployment Time**:
   - VPN Gateway can take 45+ minutes to deploy
   - This is normal Azure behavior

2. **Key Vault Access Issues**:
   - Verify your Azure identity has appropriate permissions
   - Check Key Vault access policies

3. **VM Access Problems**:
   - Ensure you're using Azure Bastion
   - Verify NSG rules allow your IP range

4. **Terraform State Issues**:
   - Use remote state for production deployments
   - Implement state locking

### Support Commands

```bash
# Validate configuration
terraform validate

# Check formatting
terraform fmt -check

# View planned changes
terraform plan

# Show current state
terraform show

# View outputs
terraform output

# Import existing resources
terraform import azurerm_resource_group.example /subscriptions/xxx/resourceGroups/xxx
```

## 🔄 Maintenance

### Regular Tasks
1. **Updates**: Keep Terraform and providers updated
2. **Security**: Review and rotate secrets quarterly
3. **Monitoring**: Check Log Analytics for anomalies
4. **Compliance**: Run Azure Policy compliance scans
5. **Backups**: Verify VM backup configurations

### Automated Maintenance
- Use Azure Automation for VM patching
- Implement Infrastructure as Code pipelines
- Set up automated security scanning

## 🤝 Contributing

1. Follow Terraform best practices
2. Maintain security standards
3. Update documentation
4. Test changes in non-production
5. Submit pull requests with clear descriptions

## 📚 Additional Resources

- [Azure Hub-Spoke Architecture](https://docs.microsoft.com/azure/architecture/reference-architectures/hybrid-networking/hub-spoke)
- [Azure Security Benchmark](https://docs.microsoft.com/security/benchmark/azure/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
- [Azure Well-Architected Framework](https://docs.microsoft.com/azure/architecture/framework/)

---

**Note**: This infrastructure deploys billable Azure resources. Review the cost estimates and configure auto-shutdown schedules for non-production environments to control costs.