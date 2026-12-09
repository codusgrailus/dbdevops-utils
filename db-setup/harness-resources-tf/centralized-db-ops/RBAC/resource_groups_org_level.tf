resource "harness_platform_resource_group" "templates" {
  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "DbOrgTemplates"
  name                 = "DB Organization Templates"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false
    resources {
      resource_type = "TEMPLATE"
    }
  }
}

resource "harness_platform_resource_group" "shared_connectors" {
  count = length(var.org_connector_ids) > 0 ? 1 : 0

  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "DbSharedConnectors"
  name                 = "DB Shared Connectors"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false
    resources {
      resource_type = "CONNECTOR"
      identifiers   = var.org_connector_ids
    }
  }
}

data "harness_platform_project_list" "db_projects" {
  count = var.db_project_list_pages

  org_id = var.org_id
  page   = count.index
  limit  = local.db_project_page_size
}

locals {
  db_project_page_size = 100
  db_project_ids = toset(flatten([
    for page in data.harness_platform_project_list.db_projects :
    [for project in coalesce(page.projects, []) : project.identifier]
  ]))
}

resource "harness_platform_resource_group" "db_resources" {
  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "DbProjectResources"
  name                 = "DB Project Resources"
  allowed_scope_levels = ["organization"]

  dynamic "included_scopes" {
    for_each = local.db_project_ids

    content {
      account_id = data.harness_platform_current_account.current.account_id
      org_id     = var.org_id
      project_id = included_scopes.value
      filter     = "EXCLUDING_CHILD_SCOPES"
    }
  }

  lifecycle {
    precondition {
      condition     = contains(local.db_project_ids, var.project_id)
      error_message = "The bootstrap identity must be able to list the target project in this organization."
    }

    precondition {
      condition     = length(coalesce(data.harness_platform_project_list.db_projects[var.db_project_list_pages - 1].projects, [])) < local.db_project_page_size
      error_message = "The last project-list page is full. Increase db_project_list_pages so child projects are not missed."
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

resource "harness_platform_resource_group" "project_deployer_templates" {
  count = length(local.project_deployments) > 0 ? 1 : 0

  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "DbProjectDeployerTemplates"
  name                 = "DB Project Deployer Templates"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false
    resources {
      resource_type = "TEMPLATE"
      identifiers   = ["FirstTimeSetupStage", "PreviewAndApproveStage", "ApplyOrRollbackStage"]
    }
  }
}

resource "harness_platform_resource_group" "project_deployer_pipelines" {
  for_each = local.project_deployments

  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "${local.project_deployer_ids[each.key]}_dbd_deploy_pipelines"
  name                 = "${each.key}-dbd-deploy-pipelines"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    project_id = coalesce(each.value.project_id, each.key)
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false
    resources {
      resource_type = "PIPELINE"
    }

    dynamic "resources" {
      for_each = var.input_set_rbac_enabled && each.value.allow_all_project_input_sets ? [1] : []
      content {
        resource_type = "INPUT_SET"
      }
    }
  }

  lifecycle {
    precondition {
      condition     = contains(local.db_project_ids, coalesce(each.value.project_id, each.key))
      error_message = "Set application_projects[${jsonencode(each.key)}].project_id to an existing project identifier in ${var.org_id} if the map key is its display name."
    }
  }
}

resource "harness_platform_resource_group" "project_deployer_connectors" {
  for_each = local.project_deployers_with_connectors

  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "${local.project_deployer_ids[each.key]}_dbd_deploy_connectors"
  name                 = "${each.key}-dbd-deploy-connectors"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false
    resources {
      resource_type = "CONNECTOR"
      identifiers   = each.value.org_connector_access_ids
    }
  }
}

resource "harness_platform_resource_group" "project_deployer_secrets" {
  for_each = local.project_deployers_with_secrets

  account_id           = data.harness_platform_current_account.current.account_id
  org_id               = var.org_id
  identifier           = "${local.project_deployer_ids[each.key]}_dbd_deploy_secrets"
  name                 = "${each.key}-dbd-deploy-secrets"
  allowed_scope_levels = ["organization"]

  included_scopes {
    account_id = data.harness_platform_current_account.current.account_id
    org_id     = var.org_id
    filter     = "EXCLUDING_CHILD_SCOPES"
  }

  resource_filter {
    include_all_resources = false
    resources {
      resource_type = "SECRET"
      identifiers   = each.value.org_secret_access_ids
    }
  }
}
