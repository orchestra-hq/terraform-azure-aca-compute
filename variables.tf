variable "name_prefix" {
  description = "The name prefix to use for most resources created by this module."
  type        = string

  validation {
    condition     = length(var.name_prefix) <= 40
    error_message = "The name prefix must be 40 characters or fewer."
  }
  validation {
    condition     = length(var.name_prefix) >= 5
    error_message = "The name prefix must be at least 5 characters."
  }

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "The name prefix must only contain lowercase letters, numbers, and hyphens (-)."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group to deploy the Azure Container App Job into."
  type        = string
}

variable "container_app_environment_name" {
  description = "Set this to the container app environment that the container app jobs will be deployed into. If not set, a public environment will be created."
  type        = string
  default     = null
}

variable "integrations" {
  description = "The integrations to deploy. Valid values are 'dbt_core' and 'python'."
  type        = list(string)
  default     = ["python", "dbt_core"]

  validation {
    condition     = alltrue([for integration in var.integrations : contains(["dbt_core", "python"], integration)])
    error_message = "The integrations must be one of 'dbt_core' or 'python'."
  }
}

variable "image_tags" {
  description = "A map representing the ACR image tags to use for each integration."
  type        = map(string)
  default = {
    python   = "2026.10.27-0",
    dbt_core = "2026.10.27-0"
  }
  validation {
    condition     = alltrue([for k in var.integrations : contains(keys(var.image_tags), lower(k))])
    error_message = "Each integration must have an image tag defined."
  }
}

variable "compute_resources" {
  description = "A map representing the compute resources (CPU and memory) to use for each integration."
  type = map(object({
    cpu    = number
    memory = string
  }))
  default = {
    python   = { cpu = "0.5", memory = "1Gi" }
    dbt_core = { cpu = "0.5", memory = "1Gi" }
  }
  validation {
    condition     = alltrue([for k in var.integrations : contains(keys(var.compute_resources), lower(k))])
    error_message = "Each integration must have compute resources defined."
  }
}

variable "aca_job_timeout_in_seconds" {
  description = "The timeout for a container app job replica to complete."
  type        = number
  default     = (60 * 60 * 6) + 600 # 6 hours + 10 minutes, to exceed Orchestra's maximum timeout
}

variable "container_app_job_env_vars" {
  description = "A map of non-secret environment variables (key:value pairs) to pass to container app jobs. Environment variables can be configured either via Terraform or Orchestra's \"Compute Resources\" UI."
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for key in keys(var.container_app_job_env_vars) :
      can(regex("^[a-zA-Z_]+$", key))
    ])
    error_message = "Secret environment variable keys must only contain letters and underscores."
  }
}

variable "container_app_job_secret_env_vars" {
  description = "A map of secret environment variables (key:value pairs) to pass to container app jobs. Environment variables can be configured either via Terraform or Orchestra's \"Compute Resources\" UI."
  type        = map(string)
  default     = {}
  sensitive   = true

  validation {
    condition = alltrue([
      for key in keys(var.container_app_job_secret_env_vars) :
      can(regex("^[a-zA-Z_]+$", key))
    ])
    error_message = "Secret environment variable keys must only contain letters and underscores."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all deployed resources ('Application' and 'DeployedBy' are included by default but can be overridden)."
  default     = {}
}

variable "orchestra_api_base_url" {
  description = "Base URL for the Orchestra API (used to fetch Azure federated credential values at plan/apply time). Only overwrite if using a non-production Orchestra environment."
  type        = string
  default     = "https://app.getorchestra.io"
}

variable "orchestra_api_key" {
  description = "Orchestra API key used to fetch federated credentials. Only required if the Terraform module is managing the Enterprise App. Set via the orchestra_api_key variable or TF_VAR_orchestra_api_key."
  type        = string
  default     = ""
  sensitive   = true

  validation {
    condition     = var.enterprise_app_name != "" || var.orchestra_api_key != ""
    error_message = "If enterprise_app_name is not set, orchestra_api_key must be set."
  }
}

variable "docker_registry_server" {
  description = "The URL of Orchestra's region-specific docker registry. Get this value from Orchestra's team."
  type        = string
}

variable "docker_registry_username" {
  description = "Docker registry username. Get this value from Orchestra's team."
  type        = string
}

variable "docker_registry_password" {
  description = "Docker registry password. Get this value from Orchestra's team. Ephemeral: it is written to Key Vault as a write-only value and never stored in Terraform state. Pass a new value together with an incremented docker_registry_password_version to rotate it."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "docker_registry_password_version" {
  description = "Increment this to write a new docker_registry_password to Key Vault. Write-only values are not tracked in state, so Terraform cannot detect a changed password on its own."
  type        = number
  default     = 1
}

variable "enterprise_app_name" {
  description = "Only set this if you do not have permissions to configure the App Registration and Enterprise App via Terraform. If set, ensure that the Enterprise Application and App Registration have been set up as documented in https://docs.getorchestra.io/docs/deployment-options/hybrid/aca_jobs."
  type        = string
  default     = ""
}
