resource "harness_platform_token" "db_account" {
  for_each = harness_platform_apikey.db_account

  account_id  = each.value.account_id
  org_id      = each.value.org_id
  identifier  = "DbServiceAccountToken"
  name        = "DB Service Account Token"
  apikey_type = each.value.apikey_type
  apikey_id   = each.value.identifier
  parent_id   = each.value.parent_id

  depends_on = [
    harness_platform_role_assignments.template_manager,
    harness_platform_role_assignments.project_provisioner,
    harness_platform_role_assignments.shared_connector_user,
  ]
}
