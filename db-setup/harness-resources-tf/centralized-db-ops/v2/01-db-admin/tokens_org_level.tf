resource "harness_platform_token" "db_admin" {
  for_each = harness_platform_apikey.db_admin

  account_id  = each.value.account_id
  org_id      = each.value.org_id
  identifier  = "DbAdminToken"
  name        = "DBAdmin Token"
  apikey_type = each.value.apikey_type
  apikey_id   = each.value.identifier
  parent_id   = each.value.parent_id

  depends_on = [harness_platform_role_assignments.db_admin]
}
