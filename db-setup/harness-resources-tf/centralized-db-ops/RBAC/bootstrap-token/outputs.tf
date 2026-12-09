output "bootstrap_token" {
  description = "Harness service-account token for the parent RBAC stack."
  value       = harness_platform_token.bootstrap.value
  sensitive   = true
}
