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

variable "opa_policy_defs_list" {
  description = "Org-scoped OPA policies and their Rego filenames."
  type = list(object({
    id        = string
    name      = string
    scope     = string
    org_id    = string
    file_name = string
  }))
  default  = []
  nullable = false

  validation {
    condition     = length(distinct([for policy in var.opa_policy_defs_list : policy.id])) == length(var.opa_policy_defs_list)
    error_message = "Use a unique ID for each OPA policy."
  }

  validation {
    condition = alltrue([
      for policy in var.opa_policy_defs_list :
      policy.scope == "org" &&
      can(regex("^[A-Za-z_][A-Za-z0-9_$]{0,127}$", policy.org_id)) &&
      can(regex("^[A-Za-z_][A-Za-z0-9_$]{0,127}$", policy.id)) &&
      can(regex("^[A-Za-z0-9_-][A-Za-z0-9_.-]*[.]rego$", policy.file_name))
    ])
    error_message = "Each OPA policy must use scope org, valid Harness IDs, and a .rego filename without directory components."
  }
}

variable "opa_policy_set_defs_list" {
  description = "Org-scoped OPA policy sets with a map of policy IDs to severity."
  type = list(object({
    id       = string
    name     = string
    type     = string
    action   = string
    scope    = string
    org_id   = string
    policies = map(string)
  }))
  default  = []
  nullable = false

  validation {
    condition     = length(distinct([for policy_set in var.opa_policy_set_defs_list : policy_set.id])) == length(var.opa_policy_set_defs_list)
    error_message = "Use a unique ID for each OPA policy set."
  }

  validation {
    condition = alltrue([
      for policy_set in var.opa_policy_set_defs_list :
      policy_set.scope == "org" &&
      can(regex("^[A-Za-z_][A-Za-z0-9_$]{0,127}$", policy_set.org_id)) &&
      can(regex("^[A-Za-z_][A-Za-z0-9_$]{0,127}$", policy_set.id)) &&
      try(length(policy_set.policies) > 0, false) &&
      try(alltrue([for severity in values(policy_set.policies) : contains(["error", "warning"], severity)]), false)
    ])
    error_message = "Each OPA policy set must use scope org, valid Harness IDs, and at least one policy with severity error or warning."
  }
}
