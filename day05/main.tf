terraform {
  required_version = ">=1.17.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.15.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "environment" {
  type        = string
  description = "Type of the environment (dev|stg|prod)"
  default     = "dev"
}

locals {
  common_tags = {
    environment = var.environment
    purpose     = "demo"
  }
}

resource "azurerm_resource_group" "demo" {
  name     = "demo-dev-japaneast-001-rg"
  location = "Japan East"
}

resource "azurerm_storage_account" "demo" {
  name                     = "demodevjapaneast001st"
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = local.common_tags
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.demo.name
}
