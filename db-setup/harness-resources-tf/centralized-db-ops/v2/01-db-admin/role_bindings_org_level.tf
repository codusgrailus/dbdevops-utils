resource "harness_platform_role_assignments" "db_admin" {
  for_each = harness_platform_service_account.db_admin

  org_id                    = each.value.org_id
  role_identifier           = "_organization_admin"
  resource_group_identifier = harness_platform_resource_group.db_admin_scope[each.value.org_id].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = each.value.identifier
  }
}
