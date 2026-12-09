resource "harness_platform_role_assignments" "bootstrap" {
  org_id                    = var.org_id
  role_identifier           = "_organization_admin"
  resource_group_identifier = harness_platform_resource_group.bootstrap.identifier

  principal {
    type       = "SERVICE_ACCOUNT"
    identifier = harness_platform_service_account.bootstrap.identifier
  }
}
