resource "azurerm_storage_account" "demo" {
  name                     = "${local.prefix_no_dash}001st"
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = local.common_tags
}
