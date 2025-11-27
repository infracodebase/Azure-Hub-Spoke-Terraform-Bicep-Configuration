output "resource_group_name" {
  description = "Name of the created resource group"
  value       = azurerm_resource_group.hub_spoke.name
}

output "hub_vnet_id" {
  description = "ID of the hub virtual network"
  value       = azurerm_virtual_network.hub.id
}

output "hub_vnet_name" {
  description = "Name of the hub virtual network"
  value       = azurerm_virtual_network.hub.name
}

output "spoke_vnet_ids" {
  description = "IDs of all spoke virtual networks"
  value = {
    prod_spoke1    = azurerm_virtual_network.prod_spoke1.id
    prod_spoke2    = azurerm_virtual_network.prod_spoke2.id
    nonprod_spoke1 = azurerm_virtual_network.nonprod_spoke1.id
    nonprod_spoke2 = azurerm_virtual_network.nonprod_spoke2.id
  }
}

output "azure_firewall_private_ip" {
  description = "Private IP address of Azure Firewall"
  value       = azurerm_firewall.main.ip_configuration[0].private_ip_address
}

output "azure_firewall_public_ip" {
  description = "Public IP address of Azure Firewall"
  value       = azurerm_public_ip.firewall.ip_address
}

output "bastion_fqdn" {
  description = "FQDN of the Azure Bastion host"
  value       = azurerm_bastion_host.main.dns_name
}

output "vpn_gateway_public_ip" {
  description = "Public IP address of the VPN Gateway"
  value       = azurerm_public_ip.vpn_gateway.ip_address
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "vm_private_ips" {
  description = "Private IP addresses of all virtual machines"
  value = {
    prod_spoke1_vms    = azurerm_network_interface.prod_spoke1_vms[*].private_ip_address
    prod_spoke2_vms    = azurerm_network_interface.prod_spoke2_vms[*].private_ip_address
    nonprod_spoke1_vms = azurerm_network_interface.nonprod_spoke1_vms[*].private_ip_address
    nonprod_spoke2_vms = azurerm_network_interface.nonprod_spoke2_vms[*].private_ip_address
  }
}

output "admin_password" {
  description = "Generated admin password for VMs (if not provided)"
  value       = var.admin_password != "" ? "Password provided by user" : try(random_password.vm_password[0].result, "No password generated")
  sensitive   = true
}

output "azure_portal_url" {
  description = "URL to view resources in Azure Portal"
  value       = "https://portal.azure.com/#@/resource${azurerm_resource_group.hub_spoke.id}"
}