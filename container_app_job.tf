locals {
  integrations     = [for k in var.integrations : lower(k)]
  python_versions  = ["3_14", "3_13", "3_12", "3_11"]
  package_managers = ["PIP", "POETRY", "UV"]
  task_defs = flatten([
    for integration in local.integrations : [
      for python_version in local.python_versions : [
        for package_manager in local.package_managers : {
          integration     = integration
          python_version  = python_version
          package_manager = package_manager
          cpu             = var.compute_resources[integration].cpu
          memory          = var.compute_resources[integration].memory
        }
      ]
    ]
  ])
}

data "azurerm_container_app_environment" "this" {
  count = local.create_container_app_environment ? 0 : 1

  name                = var.container_app_environment_name
  resource_group_name = var.resource_group_name
}

resource "azurerm_log_analytics_workspace" "this" {
  count = local.create_container_app_environment ? 1 : 0

  name                = "${var.name_prefix}-log-analytics-${local.suffix}"
  location            = local.location
  resource_group_name = data.azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}

resource "azurerm_container_app_environment" "this" {
  count = local.create_container_app_environment ? 1 : 0

  name                       = "${var.name_prefix}-aca-env-${local.suffix}"
  location                   = local.location
  resource_group_name        = data.azurerm_resource_group.this.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this[0].id
  tags                       = local.tags
}

resource "azurerm_user_assigned_identity" "this" {
  for_each = { for task in local.task_defs : "${replace(task.integration, "_", "-")}-${replace(task.python_version, "_", "-")}-${lower(task.package_manager)}" => task }

  name                = "orc-mi-${each.key}-${local.suffix}"
  resource_group_name = data.azurerm_resource_group.this.name
  location            = local.location
}

resource "azurerm_container_app_job" "this" {
  for_each = { for task in local.task_defs : "${replace(task.integration, "_", "-")}-${replace(task.python_version, "_", "-")}-${lower(task.package_manager)}" => task }

  name                         = "orc-${each.key}-${local.suffix}"
  resource_group_name          = data.azurerm_resource_group.this.name
  location                     = local.location
  container_app_environment_id = local.container_app_environment_id
  replica_timeout_in_seconds   = var.aca_job_timeout_in_seconds
  tags                         = local.tags

  lifecycle {
    ignore_changes = [workload_profile_name]
  }

  # Parallelism refers to number of replicas per execution
  # We trigger separate executions per task run, so we set parallelism to 1
  manual_trigger_config {
    parallelism              = 1
    replica_completion_count = 1
  }

  registry {
    server               = var.docker_registry_server
    username             = var.docker_registry_username
    password_secret_name = "registry-password"
  }

  secret {
    name                = "registry-password"
    identity            = azurerm_user_assigned_identity.this[each.key].id
    key_vault_secret_id = azurerm_key_vault_secret.registry_password.versionless_id
  }

  dynamic "secret" {
    for_each = var.container_app_job_secret_env_vars
    content {
      name  = local.normalized_secret_names[secret.key]
      value = secret.value
    }
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.this[each.key].id]
  }

  depends_on = [azurerm_role_assignment.container_app_job_registry_password]

  template {
    container {
      image  = "${var.docker_registry_server}/${replace(each.value.integration, "_", "-")}:${each.value.python_version}_${upper(each.value.package_manager)}-${var.image_tags[each.value.integration]}"
      name   = "compute-runner"
      cpu    = var.compute_resources[each.value.integration].cpu
      memory = var.compute_resources[each.value.integration].memory

      dynamic "env" {
        for_each = var.container_app_job_env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = var.container_app_job_secret_env_vars
        content {
          name        = env.key
          secret_name = local.normalized_secret_names[env.key]
        }
      }

      env {
        name  = "ORCHESTRA_MANAGED_IDENTITY_CLIENT_ID"
        value = azurerm_user_assigned_identity.this[each.key].client_id
      }
    }
  }
}

resource "azurerm_role_assignment" "container_app_job_secrets_storage" {
  for_each = { for task in local.task_defs : "${replace(task.integration, "_", "-")}-${replace(task.python_version, "_", "-")}-${lower(task.package_manager)}" => task }

  scope                = azurerm_storage_container.credential_management.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.this[each.key].principal_id
}

resource "azurerm_role_assignment" "container_app_job_artifacts_storage" {
  for_each = { for task in local.task_defs : "${replace(task.integration, "_", "-")}-${replace(task.python_version, "_", "-")}-${lower(task.package_manager)}" => task }

  scope                = azurerm_storage_container.artifacts.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.this[each.key].principal_id
}

resource "azurerm_role_assignment" "container_app_job_key_vault_decrypt" {
  for_each = { for task in local.task_defs : "${replace(task.integration, "_", "-")}-${replace(task.python_version, "_", "-")}-${lower(task.package_manager)}" => task }

  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Crypto User"
  principal_id         = azurerm_user_assigned_identity.this[each.key].principal_id
}

resource "azurerm_role_assignment" "container_app_job_registry_password" {
  for_each = { for task in local.task_defs : "${replace(task.integration, "_", "-")}-${replace(task.python_version, "_", "-")}-${lower(task.package_manager)}" => task }

  scope                = azurerm_key_vault_secret.registry_password.resource_versionless_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.this[each.key].principal_id
}
