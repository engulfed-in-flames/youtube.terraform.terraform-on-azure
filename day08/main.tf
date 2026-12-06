resource "azurerm_resource_group" "demo" {
  name     = "${local.prefix}-rg"
  location = var.allowed_locations[0]
}

resource "azurerm_storage_account" "demo" {
  count = length(var.storage_account_name_suffixes)
  name  = "${local.prefix_no_dash}st"
  # for_each = toset(var.storage_account_name_suffixes)
  # name     = "${local.prefix_without_dash}st${each.value}"

  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = local.common_tags
}
