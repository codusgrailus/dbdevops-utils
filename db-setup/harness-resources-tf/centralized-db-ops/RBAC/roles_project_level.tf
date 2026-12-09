resource "harness_platform_roles" "approval_reviewer" {
  org_id               = var.org_id
  project_id           = var.project_id
  identifier           = "DbApprovalReviewer"
  name                 = "DB Approval Reviewer"
  allowed_scope_levels = ["project"]
  permissions          = ["core_pipeline_view"]
}
