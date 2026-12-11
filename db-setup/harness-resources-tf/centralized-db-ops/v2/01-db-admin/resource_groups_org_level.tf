resource "harness_platform_resource_group" "db_admin_scope" {
  for_each = toset([for admin in var.dbadmin_list : admin.org_name])

  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = each.key
  identifier           = "DbAdminScope"
  name                 = "DBAdmin Organization and Projects"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = each.key
    filter     = "INCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = true
  }
}
