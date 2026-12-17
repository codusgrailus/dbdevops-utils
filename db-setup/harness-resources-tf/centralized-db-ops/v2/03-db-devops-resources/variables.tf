variable "db_provisioner_ids" {
  description = "Provider instance keys exported by db_provisioner_tokens.sh."
  type        = set(string)
  nullable    = false
}

variable "db_provisioner_tokens" {
  description = "Harness provisioner credentials exported by db_provisioner_tokens.sh."
  type        = map(string)
  sensitive   = true
  ephemeral   = true
  nullable    = false
}

variable "org_template_provisioners" {
  description = "Organization identifiers mapped to the provisioner ID that owns shared templates."
  type        = map(string)
  nullable    = false

  validation {
    condition     = alltrue([for id in values(var.org_template_provisioners) : contains(var.db_provisioner_ids, id)])
    error_message = "Source the provisioner exports from Step 2. Each template owner must match a provisioner ID in those exports."
  }
}

variable "template_generator_path" {
  description = "Path to the existing Flyway YAML generator, absolute or relative to this Terraform root."
  type        = string
  nullable    = false

  validation {
    condition     = fileexists(var.template_generator_path)
    error_message = "Set template_generator_path to an existing generator file."
  }
}

variable "template_yaml_files_list" {
  description = "Org-level stage template filenames returned by the generator."
  type        = set(string)
  default     = ["ApplyOrRollbackStage.yaml", "FirstTimeSetupStage.yaml", "PreviewAndApproveStage.yaml"]
  nullable    = false

  validation {
    condition     = length(var.template_yaml_files_list) > 0
    error_message = "Provide at least one org-level stage template."
  }
}

variable "pipeline_yaml_file" {
  description = "Pipeline YAML filename returned by the generator."
  type        = string
  default     = "sample_pipeline_using_templates.yaml"
  nullable    = false
}

variable "projects" {
  description = "Target projects, their provisioners, and the DB DevOps resources for each project."
  nullable    = false
  type = map(object({
    org_id                = string
    project_id            = string
    provisioner_token_var = string
    approver_group_id     = string
    opa_policy_set_list   = optional(list(string), [])
    db_schema = object({
      identifier        = string
      name              = optional(string)
      git_connector_ref = optional(string)
      repository        = string
      migrations_path   = string
      toml_path         = string
    })
    jdbc_connectors = map(object({
      name               = optional(string)
      url                = string
      username           = optional(string)
      username_ref       = optional(string)
      password_ref       = string
      delegate_selectors = optional(set(string), [])
    }))
    db_instances = map(object({
      name               = optional(string)
      jdbc_connector_ref = string
      branch             = string
      tags               = optional(set(string), [])
    }))
    pipeline_input_set = object({
      identifier                 = string
      name                       = optional(string)
      database_instance_ids      = optional(list(string))
      max_matrix_concurrency     = optional(number, 1)
      kubernetes_connector_ref   = string
      docker_image_connector_ref = string
      enable_baseline            = optional(bool, false)
      enable_manual_approval     = optional(bool, true)
    })
    verification_input_set = optional(object({
      identifier                = string
      name                      = optional(string)
      database_instance_ids     = optional(list(string))
      instance_expected_changes = string
    }))
  }))

  validation {
    condition     = length(var.projects) == length(toset([for project in values(var.projects) : "${project.org_id}/${project.project_id}"]))
    error_message = "Each Harness organization and project pair must appear only once."
  }

  validation {
    condition = alltrue([
      for project in values(var.projects) : contains(var.db_provisioner_ids, project.provisioner_token_var) &&
      contains(keys(var.org_template_provisioners), project.org_id)
    ])
    error_message = "Each project must reference a provisioner from the sourced Step 2 exports and an organization in org_template_provisioners."
  }

  validation {
    condition = alltrue(flatten([
      for project in values(var.projects) : [
        for connector in values(project.jdbc_connectors) :
        (try(trimspace(connector.username) != "", false) != try(trimspace(connector.username_ref) != "", false)) &&
        can(regex("^[A-Za-z_][A-Za-z0-9_$]*$", connector.password_ref))
      ]
    ]))
    error_message = "Each JDBC connector needs exactly one username or username_ref and a project-level password_ref without a scope prefix."
  }

  validation {
    condition = alltrue([
      for project in values(var.projects) : length(project.db_instances) > 0 &&
      alltrue([for instance in values(project.db_instances) : contains(keys(project.jdbc_connectors), instance.jdbc_connector_ref)]) &&
      alltrue([for id in coalesce(project.pipeline_input_set.database_instance_ids, keys(project.db_instances)) : contains(keys(project.db_instances), id)])
    ])
    error_message = "Each project needs at least one DB instance. Use configured connector IDs and DB instance IDs in references."
  }

  validation {
    condition = alltrue([
      for project in values(var.projects) :
      can(regex("^[A-Za-z_][A-Za-z0-9_$]{0,127}$", project.verification_input_set.identifier)) &&
      try(trimspace(project.verification_input_set.instance_expected_changes) != "", false) &&
      (
        project.verification_input_set.database_instance_ids == null ? true :
        length(project.verification_input_set.database_instance_ids) > 0 &&
        alltrue([for id in project.verification_input_set.database_instance_ids : contains(keys(project.db_instances), id)])
      )
      if project.verification_input_set != null
    ])
    error_message = "Each verification input set needs a valid identifier and expected changes. If specified, the instance list must contain configured DB instances."
  }

  validation {
    condition = alltrue([
      for project in values(var.projects) :
      project.pipeline_input_set.max_matrix_concurrency >= 1 &&
      floor(project.pipeline_input_set.max_matrix_concurrency) == project.pipeline_input_set.max_matrix_concurrency
      if project.verification_input_set != null
    ])
    error_message = "For Flyway verification, set max_matrix_concurrency to a positive whole number."
  }

  validation {
    condition = alltrue([
      for project in values(var.projects) :
      length(distinct(project.opa_policy_set_list)) == length(project.opa_policy_set_list) &&
      alltrue([for ref in project.opa_policy_set_list : can(regex("^((org|account)[.])?[A-Za-z_][A-Za-z0-9_$]{0,127}$", ref))])
    ])
    error_message = "opa_policy_set_list must contain unique Harness policy set identifiers, optionally prefixed with org. or account."
  }

  validation {
    condition     = alltrue([for project in values(var.projects) : can(regex("^[A-Za-z_][A-Za-z0-9_$]{0,127}$", project.approver_group_id))])
    error_message = "Use a valid project-level Harness approver group identifier for each project."
  }
}

variable "jdbc_passwords" {
  description = "JDBC password values keyed first by the projects map key, then by the connector password_ref."
  type        = map(map(string))
  nullable    = false
  sensitive   = true
}
