terraform {
  required_providers {
    harness = {
      source = "harness/harness"
    }
  }
}

variable "project" {
  description = "Project configuration validated by the Step 3 root."
  type        = any
}

variable "jdbc_passwords" {
  type      = map(string)
  sensitive = true
}

variable "source_pipeline_yaml" {
  type = string
}

variable "source_verification_pipeline_yaml" {
  type    = string
  default = null
}

locals {
  database_instance_ids = coalesce(var.project.pipeline_input_set.database_instance_ids, keys(var.project.db_instances))

  approver_group_marker = "(?m)^([ \\t]*-[ \\t]+)DbDeploymentApprovers[ \\t]*$"
  pipeline_yaml         = replace(var.source_pipeline_yaml, "/${local.approver_group_marker}/", "$1${jsonencode(var.project.approver_group_id)}")
  pipeline              = yamldecode(local.pipeline_yaml).pipeline
}
