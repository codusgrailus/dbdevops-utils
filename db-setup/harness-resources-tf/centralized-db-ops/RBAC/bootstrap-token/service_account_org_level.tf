resource "harness_platform_service_account" "bootstrap" {
  account_id = data.harness_platform_current_account.current.account_id
  org_id     = var.org_id
  identifier = var.bootstrap_service_account_name
  name       = var.bootstrap_service_account_name
  email      = var.bootstrap_service_account_email
}
