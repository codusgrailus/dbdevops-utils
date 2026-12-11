locals {
  input_set_name = coalesce(var.project.pipeline_input_set.name, var.project.pipeline_input_set.identifier)
  input_set_values = {
    dbSchema                = harness_platform_db_schema.flyway.identifier
    databaseInstanceList    = join(",", local.database_instance_ids)
    maxMatrixConcurrency    = var.project.pipeline_input_set.max_matrix_concurrency
    kubernetesConnectorRef  = var.project.pipeline_input_set.kubernetes_connector_ref
    dockerImageConnectorRef = var.project.pipeline_input_set.docker_image_connector_ref
    enableBaseline          = tostring(var.project.pipeline_input_set.enable_baseline)
    enableManualApproval    = tostring(var.project.pipeline_input_set.enable_manual_approval)
  }
}

resource "harness_platform_input_set" "flyway" {
  identifier  = var.project.pipeline_input_set.identifier
  name        = local.input_set_name
  org_id      = var.project.org_id
  project_id  = var.project.project_id
  pipeline_id = harness_platform_pipeline.flyway.identifier

  yaml = yamlencode({
    inputSet = {
      name              = local.input_set_name
      tags              = {}
      identifier        = var.project.pipeline_input_set.identifier
      orgIdentifier     = var.project.org_id
      projectIdentifier = var.project.project_id
      pipeline = {
        identifier = harness_platform_pipeline.flyway.identifier
        variables = [
          for name, value in local.input_set_values : {
            name  = name
            type  = name == "maxMatrixConcurrency" ? "Number" : "String"
            value = value
          }
        ]
      }
    }
  })

  git_details {
    store_type = "INLINE"
  }
}
