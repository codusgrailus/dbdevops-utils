data "external" "org_yaml" {
  for_each = var.org_template_provisioners

  # The generator requires a project argument. Only its org-level YAML is used here.
  program = [
    "python3", abspath(var.template_generator_path),
    "-org_id", each.key, "-proj_id", each.key, "--json",
  ]
}

locals {
  verification_org_ids = toset([
    for project in values(var.projects) : project.org_id
    if project.verification_input_set != null
  ])

  org_stage_templates = flatten([
    for org_id, provisioner in var.org_template_provisioners : [
      for filename in setunion(
        var.template_yaml_files_list,
        contains(local.verification_org_ids, org_id) ? ["VerifyFlywayChangeStage.yaml"] : [],
        ) : {
        org_id      = org_id
        provisioner = provisioner
        yaml        = data.external.org_yaml[org_id].result[filename]
        metadata    = yamldecode(data.external.org_yaml[org_id].result[filename]).template
      }
    ]
  ])

  project_policy_templates = [
    for key, project in var.projects : {
      org_id      = project.org_id
      provisioner = var.org_template_provisioners[project.org_id]
      yaml        = data.external.project_yaml[key].result["ApplyWithPolicyStage.yaml"]
      metadata    = yamldecode(data.external.project_yaml[key].result["ApplyWithPolicyStage.yaml"]).template
    } if length(project.opa_policy_set_list) > 0
  ]

  stage_templates = {
    for item in concat(local.org_stage_templates, local.project_policy_templates) :
    "${item.org_id}/${item.metadata.identifier}:${item.metadata.versionLabel}" => item
  }
}

resource "harness_platform_template" "stage" {
  for_each = local.stage_templates
  provider = harness.provisioner[each.value.provisioner]

  org_id        = each.value.org_id
  identifier    = each.value.metadata.identifier
  name          = each.value.metadata.name
  version       = each.value.metadata.versionLabel
  tags          = [for key, value in try(each.value.metadata.tags, {}) : "${key}:${value}"]
  template_yaml = each.value.yaml

  git_details {
    store_type = "INLINE"
  }
}
