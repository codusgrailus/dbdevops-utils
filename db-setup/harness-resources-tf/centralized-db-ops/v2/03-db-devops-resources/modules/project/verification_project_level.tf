locals {
  verification_pipeline = var.source_verification_pipeline_yaml == null ? null : yamldecode(var.source_verification_pipeline_yaml).pipeline
}

resource "harness_platform_pipeline" "flyway_verification" {
  count = var.project.verification_input_set == null ? 0 : 1

  org_id     = var.project.org_id
  project_id = var.project.project_id
  identifier = local.verification_pipeline.identifier
  name       = local.verification_pipeline.name
  tags       = [for key, value in try(local.verification_pipeline.tags, {}) : "${key}:${value}"]
  yaml       = var.source_verification_pipeline_yaml

  git_details {
    store_type = "INLINE"
  }

  depends_on = [harness_platform_db_instance.flyway]
}

resource "harness_platform_input_set" "flyway_verification" {
  count = var.project.verification_input_set == null ? 0 : 1

  identifier  = var.project.verification_input_set.identifier
  name        = coalesce(var.project.verification_input_set.name, var.project.verification_input_set.identifier)
  org_id      = var.project.org_id
  project_id  = var.project.project_id
  pipeline_id = harness_platform_pipeline.flyway_verification[0].identifier

  yaml = yamlencode({
    inputSet = {
      name              = coalesce(var.project.verification_input_set.name, var.project.verification_input_set.identifier)
      identifier        = var.project.verification_input_set.identifier
      orgIdentifier     = var.project.org_id
      projectIdentifier = var.project.project_id
      tags              = {}
      pipeline = {
        identifier = harness_platform_pipeline.flyway_verification[0].identifier
        variables = [
          for name, value in {
            dbSchema = local.input_set_values.dbSchema
            databaseInstances = join(",", coalesce(
              var.project.verification_input_set.database_instance_ids, local.database_instance_ids,
            ))
            instanceExpectedChanges = var.project.verification_input_set.instance_expected_changes
            maxMatrixConcurrency    = local.input_set_values.maxMatrixConcurrency
            kubernetesConnectorRef  = local.input_set_values.kubernetesConnectorRef
            dockerImageConnectorRef = local.input_set_values.dockerImageConnectorRef
            } : {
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
