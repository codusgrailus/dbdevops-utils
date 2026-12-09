variable "org_id" {
  type        = string
  description = "Harness organization ID. Use the same org_id as the RBAC stack."
}

variable "bootstrap_service_account_name" {
  type        = string
  description = "Name and identifier of the RBAC bootstrap service account."
}

variable "bootstrap_service_account_email" {
  type        = string
  description = "Team-owned email address for the RBAC bootstrap service account."
}

variable "bootstrap_api_key_name" {
  type        = string
  description = "Name and identifier of the bootstrap service-account API key."
}

variable "token_lifetime_days" {
  type        = number
  description = "Default lifetime in days for newly issued tokens under the bootstrap API key."
  default     = 30

  validation {
    condition     = var.token_lifetime_days > 0 && floor(var.token_lifetime_days) == var.token_lifetime_days
    error_message = "Set token_lifetime_days to a positive whole number."
  }
}
