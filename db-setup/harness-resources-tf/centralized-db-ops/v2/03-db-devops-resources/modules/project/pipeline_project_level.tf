resource "harness_platform_pipeline" "flyway" {
  org_id     = var.project.org_id
  project_id = var.project.project_id
  identifier = local.pipeline.identifier
  name       = local.pipeline.name
  tags       = [for key, value in try(local.pipeline.tags, {}) : "${key}:${value}"]

  yaml = local.pipeline_yaml

  git_details {
    store_type = "INLINE"
  }

  lifecycle {
    precondition {
      condition     = length(regexall(local.approver_group_marker, var.source_pipeline_yaml)) == 1
      error_message = "The pipeline YAML must contain one DbDeploymentApprovers entry to replace with the project's approver group."
    }
  }

  depends_on = [harness_platform_db_instance.flyway]
}
