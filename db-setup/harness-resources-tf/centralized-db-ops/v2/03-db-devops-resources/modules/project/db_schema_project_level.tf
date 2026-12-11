resource "harness_platform_db_schema" "flyway" {
  org_id         = var.project.org_id
  project_id     = var.project.project_id
  identifier     = var.project.db_schema.identifier
  name           = coalesce(var.project.db_schema.name, var.project.db_schema.identifier)
  migration_type = "Flyway"
  type           = "Repository"

  schema_source {
    connector = var.project.db_schema.git_connector_ref
    repo      = var.project.db_schema.repository
    location  = var.project.db_schema.migrations_path
    toml      = var.project.db_schema.toml_path
  }
}
