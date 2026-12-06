output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.demo.name
}

output "vnet_id" {
  description = "ID of the VNET"
  value       = azurerm_virtual_network.demo.id
}

output "lb_id" {
  description = "ID of the public Load Balancer"
  value       = azurerm_lb.public.id
}

output "ngw_id" {
  description = "ID of the Nat Gateway"
  value       = azurerm_nat_gateway.demo.id
}

output "lb_pip" {
  description = "Public IP of the public Load Balancer"
  value       = azurerm_public_ip.lb.ip_address
}
