resource "harness_platform_role_assignments" "approval_reviewer" {
  count = length(local.approval_pipeline_ids) > 0 ? 1 : 0

  org_id                    = var.org_id
  project_id                = var.project_id
  role_identifier           = harness_platform_roles.approval_reviewer.identifier
  resource_group_identifier = harness_platform_resource_group.approval_pipelines[0].identifier

  principal {
    type       = "USER_GROUP"
    identifier = harness_platform_usergroup.db_approvers.identifier
  }
}
