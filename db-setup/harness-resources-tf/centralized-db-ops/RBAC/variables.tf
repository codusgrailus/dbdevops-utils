variable "org_id" {
  type        = string
  description = "Existing Harness organization that owns the shared Flyway templates."
}

variable "project_id" {
  type        = string
  description = "Existing Harness project that owns the DB resources and pipelines."
}

variable "db_service_account" {
  description = "Organization service account used by DB provisioning automation."
  type = object({
    identifier = string
    email      = string
  })
}

variable "service_account_token_lifetime_days" {
  type        = number
  default     = 30
  description = "Default lifetime in days for newly issued DB provisioner and application service-account tokens."

  validation {
    condition     = var.service_account_token_lifetime_days > 0 && floor(var.service_account_token_lifetime_days) == var.service_account_token_lifetime_days
    error_message = "Set service_account_token_lifetime_days to a positive whole number."
  }
}

variable "org_connector_ids" {
  type        = set(string)
  default     = []
  description = "Existing org-level connectors the DB provisioner may view and use. Use unprefixed identifiers."
}

variable "input_set_rbac_enabled" {
  type        = bool
  default     = false
  description = "Enable input-set permission bindings when Harness has enabled PIE_INPUTSET_RBAC_PERMISSIONS."
}

variable "application_projects" {
  description = "Org-scoped deployers keyed by project name. Set project_id when the key differs from the Harness project identifier."
  type = map(object({
    email                        = string
    project_id                   = optional(string)
    allow_all_project_pipelines  = optional(bool, false)
    allow_all_project_input_sets = optional(bool, false)
    approval_pipeline_ids        = optional(set(string), [])
    org_connector_access_ids     = optional(set(string), [])
    org_secret_access_ids        = optional(set(string), [])
  }))
  default = {}

  validation {
    condition = alltrue([
      for project in keys(var.application_projects) : can(regex("^[A-Za-z_]", project))
    ])
    error_message = "Each application project name must start with a letter or underscore."
  }

  validation {
    condition = length(var.application_projects) == length(toset([
      for project in keys(var.application_projects) : lower(replace(project, "/[^A-Za-z0-9_]/", "_"))
    ]))
    error_message = "Application project names must produce distinct Harness identifiers after punctuation is replaced with underscores."
  }
}

variable "approver_group_id" {
  type        = string
  default     = "DbDeploymentApprovers"
  description = "Project user group referenced by the pipeline's manual approval step."
}

variable "approver_emails" {
  type        = list(string)
  default     = []
  description = "Harness user emails for the DB approval group."
}

variable "db_project_list_pages" {
  type        = number
  default     = 1
  description = "Number of 100-entry project-list pages to discover for the DB provisioner grant."

  validation {
    condition     = var.db_project_list_pages >= 1 && var.db_project_list_pages == floor(var.db_project_list_pages)
    error_message = "Provide a positive whole number of project-list pages."
  }
}
