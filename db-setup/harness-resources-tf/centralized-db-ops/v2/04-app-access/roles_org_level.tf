resource "harness_platform_roles" "deployer_executor" {
  org_id               = var.org_id
  identifier           = "DbAppDeployerExecutor"
  name                 = "DB App Deployer Executor"
  allowed_scope_levels = ["organization"]
  permissions = concat(
    ["core_pipeline_view", "core_pipeline_execute"],
    var.input_set_rbac_enabled ? ["core_inputset_view"] : [],
  )
}

resource "harness_platform_roles" "deployer_org_access" {
  for_each = toset([for grant in values(local.org_access_grants) : grant.resource_type])

  org_id               = var.org_id
  identifier           = "DbAppDeployer${title(lower(each.key))}Access"
  name                 = "DB App Deployer ${title(lower(each.key))} Access"
  allowed_scope_levels = ["organization"]
  permissions          = [local.org_access_roles[each.key]]
}
