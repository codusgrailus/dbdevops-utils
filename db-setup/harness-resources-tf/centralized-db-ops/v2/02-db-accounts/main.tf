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

  db_provisioners = { for account in var.dbprovisioner_list : account.id => account }
  db_deployers    = { for account in var.dbdeployer_list : account.id => account }
  db_accounts     = { for account in concat(var.dbprovisioner_list, var.dbdeployer_list) : account.id => account }

  provisioner_orgs = toset([for account in var.dbprovisioner_list : account.org_name])
  provisioners_with_connectors = {
    for id, account in local.db_provisioners : id => account
    if length(account.org_connector_ids) > 0
  }
  connector_orgs = toset([for account in local.provisioners_with_connectors : account.org_name])

  approver_groups = {
    for group in var.approver_group_list : "${group.org_name}/${group.project_id}/${group.id}" => group
  }
}
