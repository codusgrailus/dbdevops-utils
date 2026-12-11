variable "org_id" {
  description = "Harness organization identifier. Use a DBAdmin token for this organization."
  type        = string
}

variable "projects" {
  description = "App access settings keyed by existing Harness project identifier."
  type = map(object({
    deployer_id           = string
    approver_group_id     = string
    approval_pipeline_ids = set(string)
    org_template_ids      = set(string)
    org_connector_ids     = optional(set(string), [])
    org_secret_ids        = optional(set(string), [])
  }))

  validation {
    condition = alltrue([
      for app in values(var.projects) :
      length(app.approval_pipeline_ids) > 0 && length(app.org_template_ids) > 0
    ])
    error_message = "Each project must specify at least one named approval pipeline and org template."
  }

  validation {
    condition = length(distinct([
      for app in values(var.projects) : app.deployer_id
    ])) == length(var.projects)
    error_message = "Use a distinct deployer service-account ID for each project."
  }
}

variable "input_set_rbac_enabled" {
  description = "Whether to grant deployers input-set view access within their respective projects."
  type        = bool
  default     = false
}
