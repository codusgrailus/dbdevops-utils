resource "harness_platform_resource_group" "templates" {
  for_each = local.provisioner_orgs

  account_id           = local.account_id
  org_id               = each.key
  identifier           = "DbOrgTemplates"
  name                 = "DB Organization Templates"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = local.account_id
    org_id     = each.key
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false

    resources {
      resource_type = "TEMPLATE"
    }
  }
}

resource "harness_platform_resource_group" "db_resources" {
  for_each = local.db_provisioners

  account_id           = local.account_id
  org_id               = each.value.org_name
  identifier           = "${each.key}_DbProjectResources"
  name                 = "${each.key} DB Project Resources"
  allowed_scope_levels = ["organization"]

  dynamic "included_scopes" {
    for_each = each.value.project_ids

    content {
      account_id = local.account_id
      org_id     = each.value.org_name
      project_id = included_scopes.value
      filter     = "EXCLUDING_CHILD_SCOPES"
    }
  }

  resource_filter {
    include_all_resources = false

    dynamic "resources" {
      for_each = concat(
        ["DB_SCHEMA", "DB_INSTANCE", "CONNECTOR", "SECRET", "PIPELINE"],
        var.input_set_rbac_enabled ? ["INPUT_SET"] : [],
      )
      content {
        resource_type = resources.value
      }
    }
  }
}

resource "harness_platform_resource_group" "shared_connectors" {
  for_each = local.provisioners_with_connectors

  account_id           = local.account_id
  org_id               = each.value.org_name
  identifier           = "${each.key}_DbSharedConnectors"
  name                 = "${each.key} DB Shared Connectors"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = local.account_id
    org_id     = each.value.org_name
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false

    resources {
      resource_type = "CONNECTOR"
      identifiers   = each.value.org_connector_ids
    }
  }
}
