output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.demo.name
}

output "vnet_id" {
  description = "ID of the VNET"
  value       = azurerm_virtual_network.demo.id
}

output "vm_id" {
  description = "ID of the VM"
  value       = azurerm_linux_virtual_machine.demo.id
}

output "vm_public_ip" {
  description = "Public IP of the VM, for ping from local machines"
  value       = azurerm_public_ip.demo.ip_address
}
