output "key_vault_name" {
  value = azurerm_key_vault.main.name
}

output "storage_account_name" {
  value = azurerm_storage_account.main.name
}

output "eso_identity_client_id" {
  value = azurerm_user_assigned_identity.eso.client_id
}
