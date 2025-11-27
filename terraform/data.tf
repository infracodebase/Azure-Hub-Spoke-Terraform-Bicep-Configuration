# Data sources for current Azure configuration

# Get current client configuration
data "azurerm_client_config" "current" {}

# Get current subscription information
data "azurerm_subscription" "current" {}

# Note: Available locations can be retrieved via Azure CLI: az account list-locations

# Get Azure Policy definitions for compliance
data "azurerm_policy_definition" "cis_benchmark" {
  display_name = "CIS Microsoft Azure Foundations Benchmark v1.3.0"
}

# Get latest Ubuntu image
data "azurerm_platform_image" "ubuntu" {
  location  = var.location
  publisher = "Canonical"
  offer     = "0001-com-ubuntu-server-jammy"
  sku       = "22_04-lts-gen2"
}