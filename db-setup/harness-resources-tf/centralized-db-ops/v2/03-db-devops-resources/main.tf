terraform {
  required_version = ">= 1.11.0"

  required_providers {
    harness = {
      source  = "harness/harness"
      version = "~> 0.47.8"
    }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.3"
    }
  }
}

provider "harness" {
  alias    = "provisioner"
  for_each = var.db_provisioner_ids

  platform_api_key = var.db_provisioner_tokens[each.key]
}

data "external" "project_yaml" {
  for_each = var.projects

  program = concat(
    [
      "python3", abspath(var.template_generator_path),
      "-org_id", each.value.org_id, "-proj_id", each.value.project_id, "--json",
    ],
    length(each.value.opa_policy_set_list) == 0 ? [] : concat(
      ["-apply_policy_pipeline_file", var.pipeline_yaml_file],
      flatten([for ref in each.value.opa_policy_set_list : ["-apply_policy_set", ref]]),
    ),
  )
}

module "project" {
  for_each = var.projects
  source   = "./modules/project"

  providers = {
    harness = harness.provisioner[each.value.provisioner_token_var]
  }

  project              = each.value
  jdbc_passwords       = lookup(var.jdbc_passwords, each.key, {})
  source_pipeline_yaml = data.external.project_yaml[each.key].result[var.pipeline_yaml_file]

  source_verification_pipeline_yaml = each.value.verification_input_set == null ? null : data.external.project_yaml[each.key].result["verify_flyway_change_pipeline.yaml"]

  depends_on = [harness_platform_template.stage]
}
