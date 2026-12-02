terraform {
  backend "azurerm" {
    resource_group_name = "rg-tfstate"
    container_name      = "tfstate"
    key                 = "gitea-azure.tfstate"
    use_azuread_auth    = true
    # storage_account_name is passed at init: -backend-config="storage_account_name=..."
  }
}
