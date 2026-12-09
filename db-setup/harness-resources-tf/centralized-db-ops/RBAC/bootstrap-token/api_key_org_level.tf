resource "harness_platform_apikey" "bootstrap" {
  account_id                   = data.harness_platform_current_account.current.account_id
  org_id                       = var.org_id
  identifier                   = var.bootstrap_api_key_name
  name                         = var.bootstrap_api_key_name
  apikey_type                  = "SERVICE_ACCOUNT"
  parent_id                    = harness_platform_service_account.bootstrap.identifier
  default_time_to_expire_token = var.token_lifetime_days * 24 * 60 * 60 * 1000
}
