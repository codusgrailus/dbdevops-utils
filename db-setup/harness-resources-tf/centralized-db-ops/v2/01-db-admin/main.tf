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
  db_admins = { for admin in var.dbadmin_list : admin.id => admin }
}
