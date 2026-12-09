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
  service_account_token_lifetime_ms = var.service_account_token_lifetime_days * 24 * 60 * 60 * 1000

  project_deployer_ids = {
    for project in keys(var.application_projects) : project => replace(project, "/[^A-Za-z0-9_]/", "_")
  }

  project_deployments = {
    for project, app in var.application_projects : project => app
    if app.allow_all_project_pipelines
  }

  project_deployers_with_connectors = {
    for project, app in local.project_deployments : project => app
    if length(app.org_connector_access_ids) > 0
  }

  project_deployers_with_secrets = {
    for project, app in local.project_deployments : project => app
    if length(app.org_secret_access_ids) > 0
  }

  approval_pipeline_ids = toset(flatten([
    for project, app in local.project_deployments : tolist(app.approval_pipeline_ids)
    if coalesce(app.project_id, project) == var.project_id
  ]))
}
