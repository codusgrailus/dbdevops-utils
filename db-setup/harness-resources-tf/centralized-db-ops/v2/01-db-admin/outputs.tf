output "db_admin_tokens_list" {
  description = "JSON object with DBAdmin service-account tokens keyed by service-account ID."
  value = jsonencode({
    for id, token in harness_platform_token.db_admin : id => token.value
  })
  sensitive = true
}
