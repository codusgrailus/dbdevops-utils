resource "harness_platform_apikey" "db_account" {
  for_each = harness_platform_service_account.db_account

  account_id                   = each.value.account_id
  org_id                       = each.value.org_id
  identifier                   = "DbServiceAccountApiKey"
  name                         = "DB Service Account API Key"
  apikey_type                  = "SERVICE_ACCOUNT"
  parent_id                    = each.value.identifier
  default_time_to_expire_token = local.db_accounts[each.key].expiry_in_days * 24 * 60 * 60 * 1000

  lifecycle {
    precondition {
      condition = (
        local.db_accounts[each.key].expiry_in_days > 0 &&
        floor(local.db_accounts[each.key].expiry_in_days) == local.db_accounts[each.key].expiry_in_days
      )
      error_message = "Set expiry_in_days to a positive whole number for each DB service account."
    }
  }
}
