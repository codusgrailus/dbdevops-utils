output "db_provisioner_token" {
  description = "Harness service-account token for applying the Database DevOps stack."
  value       = harness_platform_token.db_provisioner.value
  sensitive   = true
}

output "project_deployer_tokens" {
  description = "JSON object with org-scoped deployer token values keyed by project name in application_projects."
  value = jsonencode({
    for project, token in harness_platform_token.project_deployer : project => token.value
  })
  sensitive = true
}
