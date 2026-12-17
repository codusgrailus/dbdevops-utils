locals {
  opa_policy_dir = "${path.module}/../../../../../flyway/templates/v2/mariadb/org-level/policies"
  opa_policies   = { for policy in var.opa_policy_defs_list : policy.id => policy }
  opa_policy_sets = {
    for policy_set in var.opa_policy_set_defs_list : policy_set.id => policy_set
  }
  opa_org_ids = toset(concat(
    [for policy in var.opa_policy_defs_list : policy.org_id],
    [for policy_set in var.opa_policy_set_defs_list : policy_set.org_id],
  ))
}

resource "harness_platform_policy" "opa" {
  for_each = local.opa_policies

  org_id     = each.value.org_id
  identifier = each.key
  name       = each.value.name
  rego       = file("${local.opa_policy_dir}/${each.value.file_name}")

  lifecycle {
    precondition {
      condition     = length(local.opa_org_ids) == 1
      error_message = "All OPA policy and policy-set entries must target the same organization."
    }

    precondition {
      condition     = fileexists("${local.opa_policy_dir}/${each.value.file_name}")
      error_message = "Rego file ${each.value.file_name} is missing from the templates' policies directory."
    }
  }
}

resource "harness_platform_policyset" "opa" {
  for_each = local.opa_policy_sets

  org_id     = each.value.org_id
  identifier = each.key
  name       = each.value.name
  type       = each.value.type
  action     = each.value.action
  enabled    = true

  dynamic "policy_references" {
    for_each = each.value.policies

    content {
      identifier = harness_platform_policy.opa[policy_references.key].identifier
      severity   = policy_references.value
    }
  }

  lifecycle {
    precondition {
      condition     = length(local.opa_org_ids) == 1
      error_message = "All OPA policy and policy-set entries must target the same organization."
    }

    precondition {
      condition     = length(setsubtract(keys(each.value.policies), keys(local.opa_policies))) == 0
      error_message = "Every policy referenced by policy set ${each.key} must have an entry in opa_policy_defs_list."
    }
  }
}
