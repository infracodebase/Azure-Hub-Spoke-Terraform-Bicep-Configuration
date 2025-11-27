# Network Interfaces for VMs
resource "azurerm_network_interface" "prod_spoke1_vms" {
  count               = 3
  name                = "${local.prefix}-prod-spoke1-vm${count.index + 1}-nic"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.prod_spoke1_default.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.all_tags
}

resource "azurerm_network_interface" "prod_spoke2_vms" {
  count               = 3
  name                = "${local.prefix}-prod-spoke2-vm${count.index + 1}-nic"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.prod_spoke2_default.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.all_tags
}

resource "azurerm_network_interface" "nonprod_spoke1_vms" {
  count               = 3
  name                = "${local.prefix}-nonprod-spoke1-vm${count.index + 1}-nic"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.nonprod_spoke1_default.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.all_tags
}

resource "azurerm_network_interface" "nonprod_spoke2_vms" {
  count               = 3
  name                = "${local.prefix}-nonprod-spoke2-vm${count.index + 1}-nic"
  location            = azurerm_resource_group.hub_spoke.location
  resource_group_name = azurerm_resource_group.hub_spoke.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.nonprod_spoke2_default.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.all_tags
}

# Virtual Machines in Production Spoke 1
resource "azurerm_linux_virtual_machine" "prod_spoke1_vms" {
  count               = 3
  name                = "${local.prefix}-prod-spoke1-vm${count.index + 1}"
  resource_group_name = azurerm_resource_group.hub_spoke.name
  location            = azurerm_resource_group.hub_spoke.location
  size                = var.vm_size_prod
  admin_username      = var.admin_username

  disable_password_authentication = false
  admin_password                  = var.admin_password != "" ? var.admin_password : random_password.vm_password[0].result

  network_interface_ids = [
    azurerm_network_interface.prod_spoke1_vms[count.index].id,
  ]

  os_disk {
    caching                = "ReadWrite"
    storage_account_type   = "Premium_LRS"
    disk_encryption_set_id = null
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  patch_assessment_mode = "AutomaticByPlatform"
  patch_mode            = "AutomaticByPlatform"

  tags = local.all_tags
}

# Virtual Machines in Production Spoke 2
resource "azurerm_linux_virtual_machine" "prod_spoke2_vms" {
  count               = 3
  name                = "${local.prefix}-prod-spoke2-vm${count.index + 1}"
  resource_group_name = azurerm_resource_group.hub_spoke.name
  location            = azurerm_resource_group.hub_spoke.location
  size                = var.vm_size_prod
  admin_username      = var.admin_username

  disable_password_authentication = false
  admin_password                  = var.admin_password != "" ? var.admin_password : random_password.vm_password[0].result

  network_interface_ids = [
    azurerm_network_interface.prod_spoke2_vms[count.index].id,
  ]

  os_disk {
    caching                = "ReadWrite"
    storage_account_type   = "Premium_LRS"
    disk_encryption_set_id = null
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  patch_assessment_mode = "AutomaticByPlatform"
  patch_mode            = "AutomaticByPlatform"

  tags = local.all_tags
}

# Virtual Machines in Non-Production Spoke 1
resource "azurerm_linux_virtual_machine" "nonprod_spoke1_vms" {
  count               = 3
  name                = "${local.prefix}-nonprod-spoke1-vm${count.index + 1}"
  resource_group_name = azurerm_resource_group.hub_spoke.name
  location            = azurerm_resource_group.hub_spoke.location
  size                = var.vm_size_nonprod
  admin_username      = var.admin_username

  disable_password_authentication = false
  admin_password                  = var.admin_password != "" ? var.admin_password : random_password.vm_password[0].result

  network_interface_ids = [
    azurerm_network_interface.nonprod_spoke1_vms[count.index].id,
  ]

  os_disk {
    caching                = "ReadWrite"
    storage_account_type   = "Standard_LRS"
    disk_encryption_set_id = null
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  patch_assessment_mode = "AutomaticByPlatform"
  patch_mode            = "AutomaticByPlatform"

  tags = local.all_tags
}

# Virtual Machines in Non-Production Spoke 2
resource "azurerm_linux_virtual_machine" "nonprod_spoke2_vms" {
  count               = 3
  name                = "${local.prefix}-nonprod-spoke2-vm${count.index + 1}"
  resource_group_name = azurerm_resource_group.hub_spoke.name
  location            = azurerm_resource_group.hub_spoke.location
  size                = var.vm_size_nonprod
  admin_username      = var.admin_username

  disable_password_authentication = false
  admin_password                  = var.admin_password != "" ? var.admin_password : random_password.vm_password[0].result

  network_interface_ids = [
    azurerm_network_interface.nonprod_spoke2_vms[count.index].id,
  ]

  os_disk {
    caching                = "ReadWrite"
    storage_account_type   = "Standard_LRS"
    disk_encryption_set_id = null
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  patch_assessment_mode = "AutomaticByPlatform"
  patch_mode            = "AutomaticByPlatform"

  tags = local.all_tags
}