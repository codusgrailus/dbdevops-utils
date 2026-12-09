resource "harness_platform_roles" "template_manager" {
  org_id               = var.org_id
  identifier           = "DbTemplateManager"
  name                 = "DB Template Manager"
  allowed_scope_levels = ["organization"]

  permissions = [
    "core_template_view",
    "core_template_access",
    "core_template_create",
    "core_template_edit",
    "core_template_delete",
  ]
}

resource "harness_platform_roles" "shared_connector_user" {
  count = length(var.org_connector_ids) > 0 ? 1 : 0

  org_id               = var.org_id
  identifier           = "DbSharedConnectorUser"
  name                 = "DB Shared Connector User"
  allowed_scope_levels = ["organization"]
  permissions          = ["core_connector_view", "core_connector_access"]
}

resource "harness_platform_roles" "db_provisioner" {
  org_id               = var.org_id
  identifier           = "DbProjectProvisioner"
  name                 = "DB Project Provisioner"
  allowed_scope_levels = ["organization"]

  permissions = concat([
    "dbops_schema_view",
    "dbops_schema_create",
    "dbops_schema_edit",
    "dbops_schema_delete",
    "dbops_instance_view",
    "dbops_instance_create",
    "dbops_instance_edit",
    "dbops_instance_delete",
    "core_connector_view",
    "core_connector_access",
    "core_connector_edit",
    "core_connector_delete",
    "core_secret_view",
    "core_secret_access",
    "core_secret_create",
    "core_secret_edit",
    "core_secret_delete",
    "core_pipeline_view",
    "core_pipeline_create",
    "core_pipeline_edit",
    "core_pipeline_delete",
    ], var.input_set_rbac_enabled ? [
    "core_inputset_view",
    "core_inputset_edit",
    "core_inputset_delete",
  ] : [])
}

resource "harness_platform_roles" "project_deployer_template_access" {
  count = length(local.project_deployments) > 0 ? 1 : 0

  org_id               = var.org_id
  identifier           = "DbProjectDeployerTemplateAccess"
  name                 = "DB Project Deployer Template Access"
  allowed_scope_levels = ["organization"]
  permissions          = ["core_template_access"]
}

resource "harness_platform_roles" "project_deployer_executor" {
  count = length(local.project_deployments) > 0 ? 1 : 0

  org_id               = var.org_id
  identifier           = "DbProjectDeployerExecutor"
  name                 = "DB Project Deployer Executor"
  allowed_scope_levels = ["organization"]
  permissions = concat(
    ["core_pipeline_view", "core_pipeline_execute"],
    var.input_set_rbac_enabled && anytrue([for app in local.project_deployments : app.allow_all_project_input_sets]) ? ["core_inputset_view"] : [],
  )
}

resource "harness_platform_roles" "project_deployer_connector_access" {
  count = length(local.project_deployers_with_connectors) > 0 ? 1 : 0

  org_id               = var.org_id
  identifier           = "DbProjectDeployerConnectorAccess"
  name                 = "DB Project Deployer Connector Access"
  allowed_scope_levels = ["organization"]
  permissions          = ["core_connector_access"]
}

resource "harness_platform_roles" "project_deployer_secret_access" {
  count = length(local.project_deployers_with_secrets) > 0 ? 1 : 0

  org_id               = var.org_id
  identifier           = "DbProjectDeployerSecretAccess"
  name                 = "DB Project Deployer Secret Access"
  allowed_scope_levels = ["organization"]
  permissions          = ["core_secret_access"]
}
