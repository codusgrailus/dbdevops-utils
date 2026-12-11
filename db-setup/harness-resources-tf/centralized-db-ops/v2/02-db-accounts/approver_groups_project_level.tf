resource "harness_platform_usergroup" "db_approvers" {
  for_each = local.approver_groups

  org_id      = each.value.org_name
  project_id  = each.value.project_id
  identifier  = each.value.id
  name        = each.value.name
  user_emails = sort(tolist(each.value.user_emails))
}
