resource "azurerm_resource_group" "demo" {
  name     = "${local.prefix}-rg"
  location = var.location
}
