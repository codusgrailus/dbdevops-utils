resource "harness_platform_service_account" "db_admin" {
  for_each = local.db_admins

  account_id = data.harness_platform_current_account.current.account_id
  org_id     = each.value.org_name
  identifier = each.value.id
  name       = each.value.name
  email      = each.value.email
}
