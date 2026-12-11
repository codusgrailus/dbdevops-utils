variable "dbprovisioner_list" {
  description = "Organization-scoped DB provisioners with explicit child projects and optional named organization connectors."
  type = list(object({
    name              = string
    id                = string
    scope             = string
    org_name          = string
    email             = string
    expiry_in_days    = number
    project_ids       = set(string)
    org_connector_ids = optional(set(string), [])
  }))
  default = []

  validation {
    condition     = alltrue([for account in var.dbprovisioner_list : length(account.id) <= 107])
    error_message = "Keep provisioner IDs at most 107 characters so the generated resource group names fit in Harness."
  }

  validation {
    condition = alltrue([
      for account in var.dbprovisioner_list : account.scope == "org" &&
      trimspace(account.org_name) != "" && length(account.project_ids) > 0 &&
      alltrue([for project_id in account.project_ids : trimspace(project_id) != ""])
    ])
    error_message = "Each provisioner must have scope org, a Harness organization identifier in org_name, and at least one project identifier."
  }
}

variable "dbdeployer_list" {
  description = "Organization-scoped app deployers. Each entry identifies the project where a later app-access step will grant access."
  type = list(object({
    name           = string
    id             = string
    scope          = string
    org_name       = string
    email          = string
    expiry_in_days = number
    project_id     = string
  }))
  default = []

  validation {
    condition = alltrue([
      for account in var.dbdeployer_list : account.scope == "org" &&
      trimspace(account.org_name) != "" && trimspace(account.project_id) != ""
    ])
    error_message = "Each deployer must have scope org, a Harness organization identifier in org_name, and a project identifier."
  }
}

variable "approver_group_list" {
  description = "Project-scoped user groups for human DB deployment approvers."
  type = list(object({
    name        = string
    id          = string
    org_name    = string
    project_id  = string
    user_emails = optional(set(string), [])
  }))
  default = []
}

variable "input_set_rbac_enabled" {
  type        = bool
  default     = false
  description = "Grant DB provisioners input-set management when Harness input-set RBAC is enabled."
}
