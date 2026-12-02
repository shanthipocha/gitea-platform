# Short suffix so globally unique names (PostgreSQL, storage, Key Vault) do not clash
resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}
