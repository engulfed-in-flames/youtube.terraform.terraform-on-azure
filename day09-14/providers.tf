provider "azurerm" {
  features {}
  resource_provider_registrations = "core" # Network, Compute, Storage
  resource_providers_to_register  = ["microsoft.insights"]
}
