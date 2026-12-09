resource "harness_platform_service_account" "db_provisioner" {
  account_id = data.harness_platform_current_account.current.account_id
  org_id     = var.org_id
  identifier = var.db_service_account.identifier
  name       = var.db_service_account.identifier
  email      = var.db_service_account.email
}

resource "harness_platform_service_account" "project_deployer" {
  for_each = var.application_projects

  account_id = data.harness_platform_current_account.current.account_id
  org_id     = var.org_id
  identifier = "${local.project_deployer_ids[each.key]}_dbd_deploy_service_account"
  name       = "${each.key}-dbd-deploy-service-account"
  email      = each.value.email
}
