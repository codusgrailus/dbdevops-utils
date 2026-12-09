resource "harness_platform_token" "db_provisioner" {
  account_id  = harness_platform_apikey.db_provisioner.account_id
  org_id      = harness_platform_apikey.db_provisioner.org_id
  identifier  = "DbProvisionerToken"
  name        = "DB Provisioner Token"
  apikey_type = harness_platform_apikey.db_provisioner.apikey_type
  apikey_id   = harness_platform_apikey.db_provisioner.identifier
  parent_id   = harness_platform_apikey.db_provisioner.parent_id

  depends_on = [
    harness_platform_role_assignments.db_template_manager,
    harness_platform_role_assignments.db_shared_connector_user,
    harness_platform_role_assignments.db_provisioner,
  ]
}

resource "harness_platform_token" "project_deployer" {
  for_each = harness_platform_apikey.project_deployer

  account_id  = each.value.account_id
  org_id      = each.value.org_id
  identifier  = "${local.project_deployer_ids[each.key]}_dbd_deploy_token"
  name        = "${each.key}-dbd-deploy-token"
  apikey_type = each.value.apikey_type
  apikey_id   = each.value.identifier
  parent_id   = each.value.parent_id
}
