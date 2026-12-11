resource "harness_platform_roles" "template_manager" {
  for_each = local.provisioner_orgs

  org_id               = each.key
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

resource "harness_platform_roles" "project_provisioner" {
  for_each = local.provisioner_orgs

  org_id               = each.key
  identifier           = "DbProjectProvisioner"
  name                 = "DB Project Provisioner"
  allowed_scope_levels = ["organization"]

  permissions = concat(
    [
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
    ],
    var.input_set_rbac_enabled ? ["core_inputset_view", "core_inputset_edit", "core_inputset_delete"] : [],
  )
}

resource "harness_platform_roles" "shared_connector_user" {
  for_each = local.connector_orgs

  org_id               = each.key
  identifier           = "DbSharedConnectorUser"
  name                 = "DB Shared Connector User"
  allowed_scope_levels = ["organization"]
  permissions          = ["core_connector_view", "core_connector_access"]
}
