resource "harness_platform_roles" "approval_reviewer" {
  for_each = var.projects

  org_id               = var.org_id
  project_id           = each.key
  identifier           = "DbAppApprovalReviewer"
  name                 = "DB App Approval Reviewer"
  allowed_scope_levels = ["project"]
  permissions          = ["core_pipeline_view"]
}
