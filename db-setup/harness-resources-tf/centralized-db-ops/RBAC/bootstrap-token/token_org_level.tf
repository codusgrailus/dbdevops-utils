resource "harness_platform_token" "bootstrap" {
  account_id  = data.harness_platform_current_account.current.account_id
  org_id      = var.org_id
  identifier  = "RbacBootstrapToken"
  name        = "RBAC Bootstrap Token"
  apikey_type = harness_platform_apikey.bootstrap.apikey_type
  apikey_id   = harness_platform_apikey.bootstrap.identifier
  parent_id   = harness_platform_service_account.bootstrap.identifier

  depends_on = [harness_platform_role_assignments.bootstrap]
}
