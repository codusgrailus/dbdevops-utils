resource "harness_platform_role_assignments" "deployer_executor" {
  for_each = var.projects

  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.deployer_executor.identifier
  resource_group_identifier = harness_platform_resource_group.deployer_pipelines[each.key].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = each.value.deployer_id
  }
}

resource "harness_platform_role_assignments" "deployer_org_access" {
  for_each = local.org_access_grants

  org_id                    = var.org_id
  role_identifier           = harness_platform_roles.deployer_org_access[each.value.resource_type].identifier
  resource_group_identifier = harness_platform_resource_group.deployer_org_access[each.key].identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = var.projects[each.value.project_id].deployer_id
  }
}
