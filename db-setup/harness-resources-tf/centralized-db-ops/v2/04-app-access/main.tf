terraform {
  required_version = ">= 1.6.0"

  required_providers {
    harness = {
      source  = "harness/harness"
      version = "~> 0.47.8"
    }
  }
}

data "harness_platform_current_account" "current" {}

locals {
  account_id = data.harness_platform_current_account.current.account_id

  org_access_roles = {
    TEMPLATE  = "core_template_access"
    CONNECTOR = "core_connector_access"
    SECRET    = "core_secret_access"
  }

  org_access_grants = merge({}, [
    for project_id, app in var.projects : {
      for resource_type, identifiers in {
        TEMPLATE  = app.org_template_ids
        CONNECTOR = app.org_connector_ids
        SECRET    = app.org_secret_ids
        } : "${project_id}/${resource_type}" => {
        project_id    = project_id
        resource_type = resource_type
        identifiers   = identifiers
      } if length(identifiers) > 0
    }
  ]...)
}
