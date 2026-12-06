output "storage_account_name" {
  description = "Name of the storage account"
  value       = [for st in azurerm_storage_account.demo : st.name]
}
