# Enhanced Security Configuration
# This file contains additional security configurations for compliance and best practices

# Key Vault for storing secrets and certificates
resource "azurerm_key_vault" "main" {
  name                       = "${local.prefix}-kv-${random_string.suffix.result}"
  location                   = azurerm_resource_group.hub_spoke.location
  resource_group_name        = azurerm_resource_group.hub_spoke.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 90
  purge_protection_enabled   = true

  # Network ACLs - Only allow access from hub network
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = var.allowed_ip_ranges
    virtual_network_subnet_ids = [
      azurerm_subnet.hub_management.id
    ]
  }

  # Enable audit logging
  rbac_authorization_enabled = true

  tags = local.all_tags
}

# Key Vault Access Policy for current deployment principal
resource "azurerm_key_vault_access_policy" "deployment" {
  key_vault_id = azurerm_key_vault.main.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Get", "List", "Set", "Delete", "Purge", "Recover"
  ]

  certificate_permissions = [
    "Get", "List", "Create", "Import", "Delete", "Purge", "Recover"
  ]

  key_permissions = [
    "Get", "List", "Create", "Delete", "Purge", "Recover", "Sign", "Verify"
  ]
}

# Store VM admin password in Key Vault
resource "azurerm_key_vault_secret" "vm_admin_password" {
  name         = "vm-admin-password"
  value        = var.admin_password != "" ? var.admin_password : random_password.vm_password[0].result
  key_vault_id = azurerm_key_vault.main.id

  depends_on = [azurerm_key_vault_access_policy.deployment]

  tags = local.all_tags
}

# Azure Security Center (Defender for Cloud) - Enable enhanced security
resource "azurerm_security_center_subscription_pricing" "vm" {
  count         = var.enable_defender ? 1 : 0
  tier          = "Standard"
  resource_type = "VirtualMachines"
}

resource "azurerm_security_center_subscription_pricing" "storage" {
  count         = var.enable_defender ? 1 : 0
  tier          = "Standard"
  resource_type = "StorageAccounts"
}

resource "azurerm_security_center_subscription_pricing" "keyvault" {
  count         = var.enable_defender ? 1 : 0
  tier          = "Standard"
  resource_type = "KeyVaults"
}

resource "azurerm_security_center_subscription_pricing" "arm" {
  count         = var.enable_defender ? 1 : 0
  tier          = "Standard"
  resource_type = "Arm"
}

resource "azurerm_security_center_subscription_pricing" "dns" {
  count         = var.enable_defender ? 1 : 0
  tier          = "Standard"
  resource_type = "Dns"
}

# Storage account for boot diagnostics and logs (with encryption)
resource "azurerm_storage_account" "diagnostics" {
  name                     = "${replace(local.prefix, "-", "")}diag${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.hub_spoke.name
  location                 = azurerm_resource_group.hub_spoke.location
  account_tier             = "Standard"
  account_replication_type = "ZRS"
  account_kind             = "StorageV2"

  # Security configurations
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  # Enable encryption at rest
  infrastructure_encryption_enabled = true

  # Network rules
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = var.allowed_ip_ranges
    virtual_network_subnet_ids = [
      azurerm_subnet.hub_management.id
    ]
  }

  # Enable advanced threat protection
  queue_encryption_key_type = "Service"
  table_encryption_key_type = "Service"

  tags = local.all_tags
}

# Enable advanced threat protection for storage
resource "azurerm_advanced_threat_protection" "storage" {
  target_resource_id = azurerm_storage_account.diagnostics.id
  enabled            = true
}

# Private endpoint for Key Vault
resource "azurerm_private_endpoint" "keyvault" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "${local.prefix}-kv-pe"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name
  subnet_id           = azurerm_subnet.hub_management.id

  private_service_connection {
    name                           = "${local.prefix}-kv-psc"
    private_connection_resource_id = azurerm_key_vault.main.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.enable_private_endpoints ? [azurerm_private_dns_zone.keyvault[0].id] : []
  }

  tags = local.all_tags
}

# Private DNS Zone for Key Vault
resource "azurerm_private_dns_zone" "keyvault" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.hub_spoke.name
  tags                = local.common_tags
}

# Link private DNS zone to hub VNet
resource "azurerm_private_dns_zone_virtual_network_link" "keyvault" {
  count                 = var.enable_private_endpoints ? 1 : 0
  name                  = "${local.prefix}-kv-dns-link"
  resource_group_name   = azurerm_resource_group.hub_spoke.name
  private_dns_zone_name = azurerm_private_dns_zone.keyvault[0].name
  virtual_network_id    = azurerm_virtual_network.hub.id
  registration_enabled  = false
  tags                  = local.common_tags
}

# Azure Policy Assignment for security baseline
resource "azurerm_subscription_policy_assignment" "security_baseline" {
  name                 = "security-baseline"
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/179d1daa-458f-4e47-8086-2a68d0d6c38f"
  subscription_id      = data.azurerm_client_config.current.subscription_id
  display_name         = "Azure Security Benchmark"
  description          = "This initiative includes policies that address a subset of Azure Security Benchmark recommendations"

  parameters = jsonencode({
    "effect" = {
      "value" = "AuditIfNotExists"
    }
  })

  identity {
    type = "SystemAssigned"
  }

  location = azurerm_resource_group.hub_spoke.location
}

# Random string for unique resource names
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}