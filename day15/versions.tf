terraform {
  required_version = ">=1.17.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.15.0"
    }

    http = {
      source  = "hashicorp/http"
      version = "~> 3.6.3"
    }
  }
}
