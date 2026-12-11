resource "azurerm_network_interface" "jump" {
  name                = "nic-jump-${var.env}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.jump.id
    private_ip_address_allocation = "Static"
    private_ip_address            = cidrhost(azurerm_subnet.jump.address_prefixes[0], 10)
  }
}

# Jump VM without a public IP and without SSH use. Docker comes from cloud-init;
# Ansible is applied through az vm run-command.
resource "azurerm_linux_virtual_machine" "jump" {
  name                  = "vm-jump-${var.env}"
  location              = azurerm_resource_group.main.location
  resource_group_name   = azurerm_resource_group.main.name
  size                  = var.jump_vm_size
  admin_username        = "lzadmin"
  network_interface_ids = [azurerm_network_interface.jump.id]
  tags                  = local.tags

  admin_ssh_key {
    username   = "lzadmin"
    public_key = var.admin_ssh_public_key
  }

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  custom_data = base64encode(file("${path.module}/cloud-init.yaml"))
}
