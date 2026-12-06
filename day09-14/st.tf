resource "azurerm_storage_account" "demo" {
  name                     = "${local.prefix_no_dash}001st"
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  default_to_oauth_authentication = true
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  public_network_access           = "Disabled"
  # https_traffic_only_enabled      = true

  network_rules {
    default_action = "Deny"
  }

  tags = local.common_tags
}
