variable "location" {
  type        = string
  description = "The Azure region where resources will be deployed"
  default     = "East US"
  validation {
    condition = contains([
      "East US", "East US 2", "West US", "West US 2", "West US 3",
      "Central US", "South Central US", "North Central US", "West Central US",
      "Canada Central", "Canada East", "Brazil South",
      "North Europe", "West Europe", "UK South", "UK West",
      "France Central", "Germany West Central", "Norway East",
      "Switzerland North", "Sweden Central",
      "Japan East", "Japan West", "Korea Central", "Korea South",
      "Asia Pacific East", "Asia Pacific Southeast",
      "Australia East", "Australia Southeast", "Australia Central",
      "South Africa North", "UAE North"
    ], var.location)
    error_message = "Location must be a valid Azure region."
  }
}

variable "environment" {
  type        = string
  description = "Environment name (prod, dev, staging)"
  default     = "dev"
  validation {
    condition     = can(regex("^(prod|dev|staging)$", var.environment))
    error_message = "Environment must be one of: prod, dev, staging."
  }
}

variable "admin_username" {
  type        = string
  description = "Administrator username for virtual machines"
  default     = "azureuser"
  sensitive   = true
}

variable "admin_password" {
  type        = string
  description = "Administrator password for virtual machines"
  default     = ""
  sensitive   = true
  validation {
    condition     = var.admin_password == "" || length(var.admin_password) >= 12
    error_message = "Password must be at least 12 characters long or empty (auto-generated)."
  }
}

variable "allowed_ip_ranges" {
  type        = list(string)
  description = "IP ranges allowed to access the bastion host"
  default     = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
  validation {
    condition = alltrue([
      for cidr in var.allowed_ip_ranges : can(cidrhost(cidr, 0))
    ])
    error_message = "All IP ranges must be valid CIDR blocks."
  }
}

variable "vm_size_prod" {
  type        = string
  description = "VM size for production workloads"
  default     = "Standard_B2s"
  validation {
    condition = contains([
      "Standard_B1s", "Standard_B1ms", "Standard_B2s", "Standard_B2ms",
      "Standard_B4ms", "Standard_D2s_v3", "Standard_D4s_v3", "Standard_D8s_v3"
    ], var.vm_size_prod)
    error_message = "VM size must be a supported Azure VM size."
  }
}

variable "vm_size_nonprod" {
  type        = string
  description = "VM size for non-production workloads"
  default     = "Standard_B1s"
  validation {
    condition = contains([
      "Standard_B1s", "Standard_B1ms", "Standard_B2s", "Standard_B2ms",
      "Standard_B4ms", "Standard_D2s_v3", "Standard_D4s_v3"
    ], var.vm_size_nonprod)
    error_message = "VM size must be a supported Azure VM size."
  }
}

variable "enable_defender" {
  type        = bool
  description = "Enable Microsoft Defender for Cloud (additional cost applies)"
  default     = true
}

variable "log_retention_days" {
  type        = number
  description = "Log Analytics workspace retention in days"
  default     = 30
  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "Log retention must be between 30 and 730 days."
  }
}

variable "enable_private_endpoints" {
  type        = bool
  description = "Enable private endpoints for PaaS services"
  default     = true
}

variable "cross_premises_gateway_ip" {
  type        = string
  description = "Public IP address of on-premises VPN gateway"
  default     = "203.0.113.1" # RFC 5737 test IP - replace with actual
  validation {
    condition     = can(regex("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$", var.cross_premises_gateway_ip))
    error_message = "Must be a valid IPv4 address."
  }
}

variable "cross_premises_address_space" {
  type        = list(string)
  description = "Address space for cross-premises network"
  default     = ["192.168.0.0/16"]
  validation {
    condition = alltrue([
      for cidr in var.cross_premises_address_space : can(cidrhost(cidr, 0))
    ])
    error_message = "All address spaces must be valid CIDR blocks."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all resources"
  default = {
    Environment = "Development"
    Project     = "HubSpoke"
    Owner       = "Infrastructure Team"
  }
}