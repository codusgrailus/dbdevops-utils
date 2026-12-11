resource "harness_platform_apikey" "db_admin" {
  for_each = harness_platform_service_account.db_admin

  account_id                   = each.value.account_id
  org_id                       = each.value.org_id
  identifier                   = "DbAdminApiKey"
  name                         = "DBAdmin API Key"
  apikey_type                  = "SERVICE_ACCOUNT"
  parent_id                    = each.value.identifier
  default_time_to_expire_token = local.db_admins[each.key].expiry_in_days * 24 * 60 * 60 * 1000
}
