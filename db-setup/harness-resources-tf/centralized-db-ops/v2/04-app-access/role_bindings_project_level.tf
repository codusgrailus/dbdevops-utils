resource "harness_platform_role_assignments" "approval_reviewer" {
  for_each = var.projects

  org_id                    = var.org_id
  project_id                = each.key
  role_identifier           = harness_platform_roles.approval_reviewer[each.key].identifier
  resource_group_identifier = harness_platform_resource_group.approval_pipelines[each.key].identifier

  principal {
    type       = "USER_GROUP"
    identifier = each.value.approver_group_id
  }
}
