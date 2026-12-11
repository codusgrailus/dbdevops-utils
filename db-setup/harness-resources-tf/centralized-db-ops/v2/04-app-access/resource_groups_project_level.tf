resource "harness_platform_resource_group" "approval_pipelines" {
  for_each = var.projects

  account_id           = local.account_id
  org_id               = var.org_id
  project_id           = each.key
  identifier           = "DbAppApprovalPipelines"
  name                 = "DB App Approval Pipelines"
  allowed_scope_levels = ["project"]

  included_scopes {
    account_id = local.account_id
    org_id     = var.org_id
    project_id = each.key
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false

    resources {
      resource_type = "PIPELINE"
      identifiers   = each.value.approval_pipeline_ids
    }
  }
}
