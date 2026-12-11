output "db_provisioner_tokens" {
  description = "JSON object with DB provisioner tokens keyed by service-account ID."
  value = jsonencode({
    for id in keys(local.db_provisioners) : id => harness_platform_token.db_account[id].value
  })
  sensitive = true
}

output "db_deployer_tokens" {
  description = "JSON object with DB deployer tokens keyed by service-account ID."
  value = jsonencode({
    for id in keys(local.db_deployers) : id => harness_platform_token.db_account[id].value
  })
  sensitive = true
}

output "db_deployer_accounts" {
  description = "Org and target project identifiers for each deployer, for use when configuring app access."
  value = {
    for id, account in local.db_deployers : id => {
      org_id     = account.org_name
      project_id = account.project_id
    }
  }
}
