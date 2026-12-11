resource "harness_platform_resource_group" "deployer_pipelines" {
  for_each = var.projects

  account_id           = local.account_id
  org_id               = var.org_id
  identifier           = "DbAppPipelines_${each.key}"
  name                 = "DB App Pipelines - ${each.key}"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = local.account_id
    org_id     = var.org_id
    project_id = each.key
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false

    resources {
      resource_type = "PIPELINE"
    }

    dynamic "resources" {
      for_each = var.input_set_rbac_enabled ? ["INPUT_SET"] : []
      content {
        resource_type = resources.value
      }
    }
  }
}

resource "harness_platform_resource_group" "deployer_org_access" {
  for_each = local.org_access_grants

  account_id           = local.account_id
  org_id               = var.org_id
  identifier           = "DbApp${title(lower(each.value.resource_type))}_${each.value.project_id}"
  name                 = "DB App ${title(lower(each.value.resource_type))} - ${each.value.project_id}"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = local.account_id
    org_id     = var.org_id
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false

    resources {
      resource_type = each.value.resource_type
      identifiers   = each.value.identifiers
    }
  }
}
