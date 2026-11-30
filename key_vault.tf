resource "azurerm_key_vault" "this" {
  name                = "orc-secrets-kv-${local.suffix}"
  location            = local.location
  resource_group_name = data.azurerm_resource_group.this.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  sku_name                   = "standard"
  soft_delete_retention_days = 30
  purge_protection_enabled   = false
  rbac_authorization_enabled = true
  tags                       = local.tags
}

resource "azurerm_role_assignment" "secrets_management_current_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Crypto Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_key" "credential_encryption" {
  name         = "${var.name_prefix}-kv-key-${local.suffix}"
  key_vault_id = azurerm_key_vault.this.id
  key_type     = "RSA"
  key_size     = 2048
  key_opts = [
    "decrypt",
    "encrypt",
    "unwrapKey",
    "wrapKey"
  ]
  tags = local.tags

  depends_on = [azurerm_role_assignment.secrets_management_current_user]
}

resource "azurerm_role_assignment" "secrets_officer_current_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "registry_password" {
  name             = "${var.name_prefix}-registry-password-${local.suffix}"
  key_vault_id     = azurerm_key_vault.this.id
  value_wo         = var.docker_registry_password
  value_wo_version = var.docker_registry_password_version
  tags             = local.tags

  depends_on = [azurerm_role_assignment.secrets_officer_current_user]
}
