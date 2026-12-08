output "resource_group_name" {
  description = "Name of the resource group name"
  value       = azurerm_resource_group.demo.name
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.demo.name
}

output "demo_vnet_id" {
  description = "ID of the demo VNET"
  value       = azurerm_virtual_network.demo.id
}

output "peer_vnet_id" {
  description = "ID of the peer VNET"
  value       = azurerm_virtual_network.peer.id
}

output "demo_bastion_names" {
  description = "Bastion names in each VNet"
  value       = { for k, b in azurerm_bastion_host.bastion : k => b.name }
}

output "vm_names" {
  description = "VM names by key in each VNet"
  value       = { for k, vm in azurerm_linux_virtual_machine.vm : k => vm.name }
}

output "vm_private_ips" {
  description = "VM private IPs by key in each VNet"
  value       = { for k, nic in azurerm_network_interface.vm : k => nic.private_ip_address }
}
