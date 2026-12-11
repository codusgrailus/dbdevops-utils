resource "harness_platform_role_assignments" "template_manager" {
  for_each = local.db_provisioners

  org_id                    = each.value.org_name
  role_identifier           = harness_platform_roles.template_manager[each.value.org_name].identifier
  resource_group_identifier = harness_platform_resource_group.templates[each.value.org_name].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.db_account[each.key].identifier
  }
}

resource "harness_platform_role_assignments" "project_provisioner" {
  for_each = local.db_provisioners

  org_id                    = each.value.org_name
  role_identifier           = harness_platform_roles.project_provisioner[each.value.org_name].identifier
  resource_group_identifier = harness_platform_resource_group.db_resources[each.key].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.db_account[each.key].identifier
  }
}

resource "harness_platform_role_assignments" "shared_connector_user" {
  for_each = local.provisioners_with_connectors

  org_id                    = each.value.org_name
  role_identifier           = harness_platform_roles.shared_connector_user[each.value.org_name].identifier
  resource_group_identifier = harness_platform_resource_group.shared_connectors[each.key].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.db_account[each.key].identifier
  }
}
