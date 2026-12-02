resource "azurerm_storage_account" "main" {
  name                            = "stgitea${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.main.name
  location                        = azurerm_resource_group.main.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  # Gitea's azureblob type authenticates with the account key, so this must stay on
  shared_access_key_enabled = true
  tags                      = azurerm_resource_group.main.tags
}

resource "azurerm_storage_container" "gitea" {
  name                  = "gitea"
  storage_account_id    = azurerm_storage_account.main.id
  container_access_type = "private"
}
