locals {
  # Common naming convention
  prefix = "${var.environment}-hubspoke"

  # Common tags
  common_tags = merge(var.tags, {
    ManagedBy = "Terraform"
    CreatedOn = formatdate("YYYY-MM-DD", timestamp())
  })

  # Network configuration
  hub_vnet_address_space       = ["10.0.0.0/16"]
  prod_spoke1_address_space    = ["10.1.0.0/16"]
  prod_spoke2_address_space    = ["10.2.0.0/16"]
  nonprod_spoke1_address_space = ["10.3.0.0/16"]
  nonprod_spoke2_address_space = ["10.4.0.0/16"]
  cross_premises_address_space = var.cross_premises_address_space

  # Subnet configurations
  hub_subnets = {
    bastion = {
      address_prefixes = ["10.0.1.0/24"]
      name             = "AzureBastionSubnet" # Required name for Bastion
    }
    firewall = {
      address_prefixes = ["10.0.2.0/24"]
      name             = "AzureFirewallSubnet" # Required name for Firewall
    }
    gateway = {
      address_prefixes = ["10.0.3.0/24"]
      name             = "GatewaySubnet" # Required name for VPN Gateway
    }
    management = {
      address_prefixes = ["10.0.4.0/24"]
      name             = "ManagementSubnet"
    }
  }

  spoke_subnets = {
    default = {
      address_prefixes = ["10.0.0.0/24"] # Will be overridden per spoke
      name             = "default"
    }
  }

  # Security configurations
  security_rules = {
    allow_ssh = {
      priority                   = 1000
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefixes    = var.allowed_ip_ranges
      destination_address_prefix = "*"
    }
    allow_rdp = {
      priority                   = 1100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "3389"
      source_address_prefixes    = var.allowed_ip_ranges
      destination_address_prefix = "*"
    }
    deny_all_inbound = {
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  }

  # Compliance tags
  compliance_tags = {
    Compliance     = "AzureSecurityBenchmark"
    DataClass      = "Internal"
    BusinessUnit   = "IT"
    CostCenter     = "Infrastructure"
    SecurityLevel  = "High"
    BackupRequired = "Yes"
  }

  # All tags combined
  all_tags = merge(local.common_tags, local.compliance_tags)
}