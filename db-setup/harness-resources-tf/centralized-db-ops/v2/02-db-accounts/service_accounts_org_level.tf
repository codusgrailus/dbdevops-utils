resource "harness_platform_service_account" "db_account" {
  for_each = local.db_accounts

  account_id = local.account_id
  org_id     = each.value.org_name
  identifier = each.value.id
  name       = each.value.name
  email      = each.value.email

  lifecycle {
    precondition {
      condition     = can(regex("^[A-Za-z_][A-Za-z0-9_]{0,127}$", each.key))
      error_message = "Service account IDs must start with a letter or underscore and use only letters, numbers, and underscores."
    }
  }
}
