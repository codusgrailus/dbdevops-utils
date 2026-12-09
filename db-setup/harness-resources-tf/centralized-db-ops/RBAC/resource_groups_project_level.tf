resource "harness_platform_resource_group" "approval_pipelines" {
  count = length(local.approval_pipeline_ids) > 0 ? 1 : 0

  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  project_id           = var.project_id
  identifier           = "DbApprovalPipelines"
  name                 = "DB Approval Pipelines"
  allowed_scope_levels = ["project"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    project_id = var.project_id
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false

    resources {
      resource_type = "PIPELINE"
      identifiers   = local.approval_pipeline_ids
    }
  }
}
