resource "harness_platform_role_assignments" "db_template_manager" {
  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.template_manager.identifier
  resource_group_identifier = harness_platform_resource_group.templates.identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.db_provisioner.identifier
  }
}

resource "harness_platform_role_assignments" "db_shared_connector_user" {
  count = length(var.org_connector_ids) > 0 ? 1 : 0

  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.shared_connector_user[0].identifier
  resource_group_identifier = harness_platform_resource_group.shared_connectors[0].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.db_provisioner.identifier
  }
}

resource "harness_platform_role_assignments" "db_provisioner" {
  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.db_provisioner.identifier
  resource_group_identifier = harness_platform_resource_group.db_resources.identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.db_provisioner.identifier
  }
}

resource "harness_platform_role_assignments" "project_deployer_template_access" {
  for_each = local.project_deployments

  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.project_deployer_template_access[0].identifier
  resource_group_identifier = harness_platform_resource_group.project_deployer_templates[0].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.project_deployer[each.key].identifier
  }
}

resource "harness_platform_role_assignments" "project_deployer_executor" {
  for_each = local.project_deployments

  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.project_deployer_executor[0].identifier
  resource_group_identifier = harness_platform_resource_group.project_deployer_pipelines[each.key].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.project_deployer[each.key].identifier
  }
}

resource "harness_platform_role_assignments" "project_deployer_connector_access" {
  for_each = local.project_deployers_with_connectors

  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.project_deployer_connector_access[0].identifier
  resource_group_identifier = harness_platform_resource_group.project_deployer_connectors[each.key].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.project_deployer[each.key].identifier
  }
}

resource "harness_platform_role_assignments" "project_deployer_secret_access" {
  for_each = local.project_deployers_with_secrets

  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.project_deployer_secret_access[0].identifier
  resource_group_identifier = harness_platform_resource_group.project_deployer_secrets[each.key].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.project_deployer[each.key].identifier
  }
}
