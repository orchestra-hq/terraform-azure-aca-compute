# terraform-azure-aca-compute

Deploy an Azure Container App Job (with relevant resources) for a hybrid compute resource in Orchestra. See [Orchestra docs](https://docs.getorchestra.io/docs/deployment-options/hybrid/aca_jobs) for more details.

## Contributing

When making contributions, ensure that pre-commit is installed and enabled, (e.g. by running `pre-commit install`).

## Secrets and Terraform state

`docker_registry_password` is an ephemeral input: it is written to Key Vault as a write-only value, and the container app jobs read it by Key Vault reference, so it is never stored in Terraform state. Callers need no change, but to rotate the password pass the new value together with an incremented `docker_registry_password_version`. The first apply after upgrading rewrites the existing state without the password. The identity running Terraform is granted `Key Vault Secrets Officer` on the module's Key Vault.

`orchestra_api_key` and `container_app_job_secret_env_vars` are still stored in state.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.12.1 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~> 3.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.54 |
| <a name="requirement_http"></a> [http](#requirement\_http) | ~> 3.4 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azuread"></a> [azuread](#provider\_azuread) | 3.8.0 |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.66.0 |
| <a name="provider_http"></a> [http](#provider\_http) | 3.5.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.8.1 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azuread_application.this](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application) | resource |
| [azuread_application_federated_identity_credential.this](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application_federated_identity_credential) | resource |
| [azuread_service_principal.this](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azurerm_container_app_environment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_environment) | resource |
| [azurerm_container_app_job.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_app_job) | resource |
| [azurerm_key_vault.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault) | resource |
| [azurerm_key_vault_key.credential_encryption](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_key) | resource |
| [azurerm_key_vault_secret.registry_password](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_secret) | resource |
| [azurerm_log_analytics_workspace.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/log_analytics_workspace) | resource |
| [azurerm_role_assignment.container_app_job_artifacts_storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.container_app_job_key_vault_decrypt](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.container_app_job_registry_password](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.container_app_job_resource_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.container_app_job_secrets_storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.log_analytics_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.secrets_management](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.secrets_management_current_user](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.secrets_officer_current_user](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.storage_blob_data](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_storage_account.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.artifacts](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |
| [azurerm_storage_container.credential_management](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |
| [azurerm_user_assigned_identity.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |
| [random_id.random_suffix](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id) | resource |
| [azuread_service_principal.this](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/service_principal) | data source |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |
| [azurerm_container_app_environment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/container_app_environment) | data source |
| [azurerm_resource_group.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/resource_group) | data source |
| [azurerm_subscription.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/subscription) | data source |
| [http_http.federated_credentials](https://registry.terraform.io/providers/hashicorp/http/latest/docs/data-sources/http) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aca_job_timeout_in_seconds"></a> [aca\_job\_timeout\_in\_seconds](#input\_aca\_job\_timeout\_in\_seconds) | The timeout for a container app job replica to complete. | `number` | `22200` | no |
| <a name="input_compute_resources"></a> [compute\_resources](#input\_compute\_resources) | A map representing the compute resources (CPU and memory) to use for each integration. | <pre>map(object({<br/>    cpu    = number<br/>    memory = string<br/>  }))</pre> | <pre>{<br/>  "dbt_core": {<br/>    "cpu": "0.5",<br/>    "memory": "1Gi"<br/>  },<br/>  "python": {<br/>    "cpu": "0.5",<br/>    "memory": "1Gi"<br/>  }<br/>}</pre> | no |
| <a name="input_container_app_environment_name"></a> [container\_app\_environment\_name](#input\_container\_app\_environment\_name) | Set this to the container app environment that the container app jobs will be deployed into. If not set, a public environment will be created. | `string` | `null` | no |
| <a name="input_container_app_job_env_vars"></a> [container\_app\_job\_env\_vars](#input\_container\_app\_job\_env\_vars) | A map of non-secret environment variables (key:value pairs) to pass to container app jobs. Environment variables can be configured either via Terraform or Orchestra's "Compute Resources" UI. | `map(string)` | `{}` | no |
| <a name="input_container_app_job_secret_env_vars"></a> [container\_app\_job\_secret\_env\_vars](#input\_container\_app\_job\_secret\_env\_vars) | A map of secret environment variables (key:value pairs) to pass to container app jobs. Environment variables can be configured either via Terraform or Orchestra's "Compute Resources" UI. | `map(string)` | `{}` | no |
| <a name="input_docker_registry_password"></a> [docker\_registry\_password](#input\_docker\_registry\_password) | Docker registry password. Get this value from Orchestra's team. Ephemeral: it is written to Key Vault as a write-only value and never stored in Terraform state. Pass a new value together with an incremented docker\_registry\_password\_version to rotate it. | `string` | n/a | yes |
| <a name="input_docker_registry_password_version"></a> [docker\_registry\_password\_version](#input\_docker\_registry\_password\_version) | Increment this to write a new docker\_registry\_password to Key Vault. Write-only values are not tracked in state, so Terraform cannot detect a changed password on its own. | `number` | `1` | no |
| <a name="input_docker_registry_server"></a> [docker\_registry\_server](#input\_docker\_registry\_server) | The URL of Orchestra's region-specific docker registry. Get this value from Orchestra's team. | `string` | n/a | yes |
| <a name="input_docker_registry_username"></a> [docker\_registry\_username](#input\_docker\_registry\_username) | Docker registry username. Get this value from Orchestra's team. | `string` | n/a | yes |
| <a name="input_enterprise_app_name"></a> [enterprise\_app\_name](#input\_enterprise\_app\_name) | Only set this if you do not have permissions to configure the App Registration and Enterprise App via Terraform. If set, ensure that the Enterprise Application and App Registration have been set up as documented in https://docs.getorchestra.io/docs/deployment-options/hybrid/aca_jobs. | `string` | `""` | no |
| <a name="input_image_tags"></a> [image\_tags](#input\_image\_tags) | A map representing the ACR image tags to use for each integration. | `map(string)` | <pre>{<br/>  "dbt_core": "2026.10.27-0",<br/>  "python": "2026.10.27-0"<br/>}</pre> | no |
| <a name="input_integrations"></a> [integrations](#input\_integrations) | The integrations to deploy. Valid values are 'dbt\_core' and 'python'. | `list(string)` | <pre>[<br/>  "python",<br/>  "dbt_core"<br/>]</pre> | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | The name prefix to use for most resources created by this module. | `string` | n/a | yes |
| <a name="input_orchestra_api_base_url"></a> [orchestra\_api\_base\_url](#input\_orchestra\_api\_base\_url) | Base URL for the Orchestra API (used to fetch Azure federated credential values at plan/apply time). Only overwrite if using a non-production Orchestra environment. | `string` | `"https://app.getorchestra.io"` | no |
| <a name="input_orchestra_api_key"></a> [orchestra\_api\_key](#input\_orchestra\_api\_key) | Orchestra API key used to fetch federated credentials. Only required if the Terraform module is managing the Enterprise App. Set via the orchestra\_api\_key variable or TF\_VAR\_orchestra\_api\_key. | `string` | `""` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Name of the resource group to deploy the Azure Container App Job into. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to all deployed resources ('Application' and 'DeployedBy' are included by default but can be overridden). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_orchestra_compute_resource_inputs"></a> [orchestra\_compute\_resource\_inputs](#output\_orchestra\_compute\_resource\_inputs) | n/a |
<!-- END_TF_DOCS -->
