resource "harness_platform_usergroup" "db_approvers" {
  org_id      = var.org_id
  project_id  = var.project_id
  identifier  = var.approver_group_id
  name        = "DB Deployment Approvers"
  user_emails = var.approver_emails
}
