# terraform {
#   backend "azurerm" {
#     use_azuread_auth     = true
#     tenant_id            = "00000000-0000-0000-0000-000000000000"
#     client_id            = "00000000-0000-0000-0000-000000000000"
#     storage_account_name = "demodevjapaneast001st"
#     container_name       = "tfstate"
#     key                  = "dev.terraform.tfstate"
#   }
# }
