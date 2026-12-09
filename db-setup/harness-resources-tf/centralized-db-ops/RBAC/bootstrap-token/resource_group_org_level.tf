resource "harness_platform_resource_group" "bootstrap" {
  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "DbRbacBootstrapScope"
  name                 = "DB RBAC Bootstrap Organization and Projects"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    filter     = "INCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = true
  }
}
