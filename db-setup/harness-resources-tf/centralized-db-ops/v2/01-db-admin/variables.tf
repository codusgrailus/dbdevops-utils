variable "dbadmin_list" {
  description = "DBAdmin service accounts. Use the existing Harness organization identifier as org_name."
  type = list(object({
    name           = string
    id             = string
    scope          = string
    org_name       = string
    email          = string
    expiry_in_days = number
  }))

  validation {
    condition     = length(var.dbadmin_list) > 0
    error_message = "Provide at least one DBAdmin service account."
  }

  validation {
    condition = (
      length(distinct([for admin in var.dbadmin_list : admin.id])) == length(var.dbadmin_list) &&
      alltrue([for admin in var.dbadmin_list : can(regex("^[A-Za-z_][A-Za-z0-9_]{0,127}$", admin.id))])
    )
    error_message = "DBAdmin IDs must be unique, start with a letter or underscore, and use only letters, numbers, and underscores."
  }

  validation {
    condition = alltrue([
      for admin in var.dbadmin_list : admin.scope == "org" && trimspace(admin.org_name) != ""
    ])
    error_message = "Set scope to org and provide an existing Harness organization identifier in org_name."
  }

  validation {
    condition = alltrue([
      for admin in var.dbadmin_list : admin.expiry_in_days > 0 && floor(admin.expiry_in_days) == admin.expiry_in_days
    ])
    error_message = "Set expiry_in_days to a positive whole number for each DBAdmin."
  }
}
