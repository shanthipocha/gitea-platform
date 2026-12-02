resource "azurerm_user_assigned_identity" "eso" {
  name                = "id-${var.project}-eso"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  tags                = azurerm_resource_group.main.tags
}

# Trusts exactly one ServiceAccount: gitea/eso-keyvault, via the AKS OIDC issuer
resource "azurerm_federated_identity_credential" "eso" {
  name      = "eso-keyvault"
  parent_id = azurerm_user_assigned_identity.eso.id
  audience  = ["api://AzureADTokenExchange"]
  issuer    = azurerm_kubernetes_cluster.main.oidc_issuer_url
  subject   = "system:serviceaccount:gitea:eso-keyvault"
}

# Read-only access to secrets
resource "azurerm_role_assignment" "eso_kv_user" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.eso.principal_id
}
