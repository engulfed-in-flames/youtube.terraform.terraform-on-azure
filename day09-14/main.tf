resource "azurerm_virtual_network" "demo" {
  name                = "${local.prefix}-vnet"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  address_space       = ["10.0.0.0/16"]

  tags = local.common_tags
}

resource "azurerm_subnet" "demo" {
  name                 = "${local.prefix}-snet"
  resource_group_name  = azurerm_resource_group.demo.name
  virtual_network_name = azurerm_virtual_network.demo.name
  address_prefixes     = ["10.0.0.0/24"]
}

resource "azurerm_network_security_group" "demo" {
  name                = "${local.prefix}-nsg"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name

  tags = local.common_tags
}

resource "azurerm_network_security_rule" "allow_http" {
  name                        = "allow-http"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.demo.name
  network_security_group_name = azurerm_network_security_group.demo.name
}

resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "allow-ssh"
  priority                    = 101
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = local.my_ip_cidr
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.demo.name
  network_security_group_name = azurerm_network_security_group.demo.name
}

resource "azurerm_subnet_network_security_group_association" "demo" {
  subnet_id                 = azurerm_subnet.demo.id
  network_security_group_id = azurerm_network_security_group.demo.id
}

# Load Balancer for allowing inbound HTTP & SSH traffic
resource "azurerm_public_ip" "lb" {
  name                = "${local.prefix}-lb-pip"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  domain_name_label   = "${azurerm_resource_group.demo.name}-terramino"

  tags = local.common_tags
}

resource "azurerm_lb" "public" {
  name                = "${local.prefix}-public-lb"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = azurerm_public_ip.lb.name
    public_ip_address_id = azurerm_public_ip.lb.id
  }

  tags = local.common_tags
}

resource "azurerm_lb_backend_address_pool" "public" {
  name            = "${local.prefix}-public-lb-backend-address-pool"
  loadbalancer_id = azurerm_lb.public.id
}

resource "azurerm_lb_rule" "http" {
  name                           = "http"
  loadbalancer_id                = azurerm_lb.public.id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = azurerm_public_ip.lb.name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.public.id]
  probe_id                       = azurerm_lb_probe.http.id

  disable_outbound_snat = true # Replace a private source IP address with a public IP address
}

resource "azurerm_lb_probe" "http" {
  name            = "http-probe"
  loadbalancer_id = azurerm_lb.public.id
  protocol        = "Http"
  port            = 80
  request_path    = "/"
}

resource "azurerm_lb_nat_rule" "ssh" {
  name                           = "ssh"
  resource_group_name            = azurerm_resource_group.demo.name
  loadbalancer_id                = azurerm_lb.public.id
  protocol                       = "Tcp"
  frontend_port_start            = 50000
  frontend_port_end              = 50119
  backend_port                   = 22
  frontend_ip_configuration_name = azurerm_public_ip.lb.name
  backend_address_pool_id        = azurerm_lb_backend_address_pool.public.id
}

resource "azurerm_public_ip" "ngw" {
  name                = "${local.prefix}-ngw-pip"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1"]

  tags = local.common_tags
}

# Nat Gateway for outbound traffic
resource "azurerm_nat_gateway" "demo" {
  name                    = "${local.prefix}-ngw"
  location                = azurerm_resource_group.demo.location
  resource_group_name     = azurerm_resource_group.demo.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
  zones                   = ["1"]

  tags = local.common_tags
}

resource "azurerm_subnet_nat_gateway_association" "demo" {
  subnet_id      = azurerm_subnet.demo.id
  nat_gateway_id = azurerm_nat_gateway.demo.id
}

resource "azurerm_nat_gateway_public_ip_association" "demo" {
  public_ip_address_id = azurerm_public_ip.ngw.id
  nat_gateway_id       = azurerm_nat_gateway.demo.id
}

# VM Scale Set
resource "azurerm_linux_virtual_machine_scale_set" "demo" {
  name                        = "${local.prefix}-vmss"
  resource_group_name         = azurerm_resource_group.demo.name
  location                    = azurerm_resource_group.demo.location
  sku                         = var.vm_config.size
  instances                   = 3
  platform_fault_domain_count = 1 # For zonal deployments, this must be set to 1
  zones                       = ["1"]

  custom_data = base64encode(file("${path.module}/templates/custom_data.sh"))

  admin_username = "azureuser"

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("${path.module}/.ssh/demo-key.pub")
  }

  source_image_reference {
    publisher = var.vm_config.publisher
    offer     = var.vm_config.offer
    sku       = var.vm_config.sku
    version   = var.vm_config.version
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  network_interface {
    name    = "${local.prefix}-vmss-nic"
    primary = true

    ip_configuration {
      name                                   = "default"
      primary                                = true
      subnet_id                              = azurerm_subnet.demo.id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.public.id]
    }
  }

  boot_diagnostics {
    storage_account_uri = ""
  }

  # Ignore changes to the instances property, so that the VMSS is not recreated when the number of instances is changed
  lifecycle {
    ignore_changes = [instances]
  }
}

resource "azurerm_monitor_autoscale_setting" "demo" {
  name                = "${local.prefix}-autoscale"
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name
  target_resource_id  = azurerm_linux_virtual_machine_scale_set.demo.id
  enabled             = true

  profile {
    name = "${local.prefix}-autoscale-profile"

    capacity {
      default = 3
      minimum = 1
      maximum = 5
    }

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.demo.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 75
        metric_namespace   = "microsoft.compute/virtualmachinescalesets"

        # Same even if the `dimensions` block is removed
        # dimensions {
        #   name     = "VMName"
        #   operator = "Equals"
        #   values   = ["*"]
        # }
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT1M"
      }
    }

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.demo.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 25
        metric_namespace   = "microsoft.compute/virtualmachinescalesets"
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT1M"
      }
    }
  }
}
