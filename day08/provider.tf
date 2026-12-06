provider "azurerm" {
  features {}
  resource_provider_registrations = "core"  # Network, Compute, Storage
}
