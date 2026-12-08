# Azure Bastion Host
# A user connects to Bastion over HTTPS (443), either from the Azure portal or with the command `az network bastion`
# SSH only happens between Bastion and the target VM, not between the user and Bastion.

# Peering Connection
# No need to create NSG or its rules because the default rules already allow Bastion -> VM and VM <-> VM connections across the peering.
# For hardening, put `DenyAllInbound` rule at a low-priority number and explicit allow rules at high-priority numbers

# Network
resource "azurerm_virtual_network" "demo" {
  name                = "${local.prefix}-vnet"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  address_space       = ["10.0.1.0/24"]

  tags = local.common_tags
}

resource "azurerm_virtual_network" "peer" {
  name                = "${local.prefix}-peer-vnet"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  address_space       = ["10.0.2.0/24"]

  tags = local.common_tags
}

resource "azurerm_subnet" "demo" {
  name                 = "${local.prefix}-snet"
  resource_group_name  = azurerm_resource_group.demo.name
  virtual_network_name = azurerm_virtual_network.demo.name
  address_prefixes     = ["10.0.1.0/26"]
}

resource "azurerm_subnet" "demo_bastion" {
  name                 = "AzureBastionSubnet" # The bastion subnet must be named exactly `AzureBastionSubnet`.
  resource_group_name  = azurerm_resource_group.demo.name
  virtual_network_name = azurerm_virtual_network.demo.name
  address_prefixes     = ["10.0.1.64/26"] # The subnet must be /26 or larger
}

resource "azurerm_subnet" "peer" {
  name                 = "${local.prefix}-peer-snet"
  resource_group_name  = azurerm_resource_group.demo.name
  virtual_network_name = azurerm_virtual_network.peer.name
  address_prefixes     = ["10.0.2.0/26"]
}

resource "azurerm_subnet" "peer_bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.demo.name
  virtual_network_name = azurerm_virtual_network.peer.name
  address_prefixes     = ["10.0.2.64/26"]
}

# VNet Peering
resource "azurerm_virtual_network_peering" "demo_to_peer" {
  name                         = "${local.prefix}-demo-to-peer"
  resource_group_name          = azurerm_resource_group.demo.name
  virtual_network_name         = azurerm_virtual_network.demo.name
  remote_virtual_network_id    = azurerm_virtual_network.peer.id
  allow_virtual_network_access = true

  # Force a route sync from the remote virtual network to the local virtual network
  # without destroying and recreating the peering
  triggers = {
    remote_address_space = join(",", azurerm_virtual_network.peer.address_space)
  }
}

resource "azurerm_virtual_network_peering" "peer_to_demo" {
  name                         = "${local.prefix}-peer-to-demo"
  resource_group_name          = azurerm_resource_group.demo.name
  virtual_network_name         = azurerm_virtual_network.peer.name
  remote_virtual_network_id    = azurerm_virtual_network.demo.id
  allow_virtual_network_access = true

  triggers = {
    remote_address_space = join(",", azurerm_virtual_network.demo.address_space)
  }

  depends_on = [azurerm_virtual_network_peering.demo_to_peer]
}

# Bastion
locals {
  bastions = {
    demo = {
      subnet_id = azurerm_subnet.demo_bastion.id
    }
    peer = {
      subnet_id = azurerm_subnet.peer_bastion.id
    }
  }
}

resource "azurerm_public_ip" "bastion" {
  for_each = local.bastions

  name                = "${local.prefix}-${each.key}-bastion-pip"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.common_tags
}

resource "azurerm_bastion_host" "bastion" {
  for_each = local.bastions

  name                = "${local.prefix}-${each.key}-bastion"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name

  shareable_link_enabled = false
  file_copy_enabled      = false

  ip_configuration {
    name                 = "default"
    subnet_id            = each.value.subnet_id
    public_ip_address_id = azurerm_public_ip.bastion[each.key].id
  }

  tags = local.common_tags
}

# VM
locals {
  vms = {
    demo = {
      nic_name   = "${local.prefix}-demo-nic"
      subnet_id  = azurerm_subnet.demo.id
      public_key = "${path.module}/.ssh/demo-key.pub"
    }
    peer = {
      nic_name   = "${local.prefix}-peer-nic"
      subnet_id  = azurerm_subnet.peer.id
      public_key = "${path.module}/.ssh/demo-key.pub"
    }
  }
}

# To manage the Resource Provider registration with the "azurerm_resource_provider_registration" resource,
# prevent Terraform from registering Resource Providers automatically
resource "azurerm_resource_provider_registration" "compute" {
  name = "Microsoft.Compute"

  feature {
    name       = "EncryptionAtHost"
    registered = true
  }
}

resource "azurerm_network_interface" "vm" {
  for_each = local.vms

  name                = each.value.nic_name
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = each.value.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.common_tags
}

resource "azurerm_linux_virtual_machine" "vm" {
  depends_on = [azurerm_resource_provider_registration.compute]
  for_each   = local.vms

  name                  = "${local.prefix}-${each.key}-vm"
  resource_group_name   = azurerm_resource_group.demo.name
  location              = azurerm_resource_group.demo.location
  size                  = var.vm_config.size
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.vm[each.key].id]

  secure_boot_enabled             = true
  vtpm_enabled                    = true
  disable_password_authentication = true # When true, at least one `admin_ssh_key` block is required.

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(each.value.public_key)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = var.vm_config.publisher
    offer     = var.vm_config.offer
    sku       = var.vm_config.sku
    version   = var.vm_config.version
  }

  boot_diagnostics {}

  tags = local.common_tags
}
