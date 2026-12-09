resource "harness_platform_apikey" "db_provisioner" {
  account_id                   = harness_platform_service_account.db_provisioner.account_id
  org_id                       = harness_platform_service_account.db_provisioner.org_id
  identifier                   = "DbProvisionerApiKey"
  name                         = "DB Provisioner API Key"
  apikey_type                  = "SERVICE_ACCOUNT"
  parent_id                    = harness_platform_service_account.db_provisioner.identifier
  default_time_to_expire_token = local.service_account_token_lifetime_ms
}

resource "harness_platform_apikey" "project_deployer" {
  for_each = harness_platform_service_account.project_deployer

  account_id                   = each.value.account_id
  org_id                       = each.value.org_id
  identifier                   = "${local.project_deployer_ids[each.key]}_dbd_deploy_api_key"
  name                         = "${each.key}-dbd-deploy-api-key"
  apikey_type                  = "SERVICE_ACCOUNT"
  parent_id                    = each.value.identifier
  default_time_to_expire_token = local.service_account_token_lifetime_ms
}
