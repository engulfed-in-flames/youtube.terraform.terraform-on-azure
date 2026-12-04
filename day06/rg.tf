resource "azurerm_resource_group" "demo" {
  name     = "${local.prefix}-rg"
  location = "Japan East"
}
