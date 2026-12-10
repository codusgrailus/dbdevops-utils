# Set up Harness DB DevOps

Start in the `dbdevops-utils` repository root and run the steps in order in the same shell. Replace the token placeholders with the values from your account.

## Step 1 — Create the bootstrap service account

Use an existing **Account Admin** token. The bootstrap service account gets **Organization Admin** access to the target org and its child projects.

```bash
cd db-setup/harness-resources-tf/centralized-db-ops/RBAC/bootstrap-token

export HARNESS_ACCOUNT_ID='XXXXXXXXXXXXXXXXXXXX'
export HARNESS_PLATFORM_API_KEY='pat.XXXXXXXXXXXXXXXXXXXX'

tofu init
tofu plan
tofu apply

# Copy the bootstrap service-account token for Step 2.
tofu output -raw bootstrap_token && echo
```

## Step 2 — Create the DB provisioner and app deployer

In `centralized-db-ops/RBAC/terraform.tfvars`, set this under `application_projects["payments-team-A1"]` for the first apply.

```hcl
allow_all_project_pipelines = false
approval_pipeline_ids       = ["TemplateTestNov20_v01"]
```

With `false`, Terraform creates the service accounts, tokens, and DB provisioner grants. The app and approver grants wait until the named templates and approval pipeline exist.

```bash
# Move from RBAC/bootstrap-token to RBAC.
cd ..

# Paste the bootstrap token from Step 1.
export HARNESS_PLATFORM_API_KEY='sat.XXXXXXXXXXXXXXXXXXXX'

tofu init
tofu plan
tofu apply

# Copy the DB provisioner token for Step 3.
tofu output -raw db_provisioner_token && echo
```

## Step 3 — Create the DB DevOps resources

Use the **DB provisioner token** to create the schema, instances, JDBC resources, org-level stage templates, project pipeline, and input set.

```bash
# Move from RBAC to centralized-db-ops.
cd ..

# Paste the DB provisioner token from Step 2.
export HARNESS_PLATFORM_API_KEY='sat.XXXXXXXXXXXXXXXXXXXX'

tofu init
tofu plan
tofu apply
```

## Step 4 — Grant app access and run the pipeline

After the DB stack creates the templates and pipeline, set `allow_all_project_pipelines = true` under `payments-team-A1` in `RBAC/terraform.tfvars`. Add the intended human approvers to `approver_emails`.

```bash
# Move from centralized-db-ops back to RBAC.
cd RBAC

# Paste the bootstrap token from Step 1 again.
export HARNESS_PLATFORM_API_KEY='sat.XXXXXXXXXXXXXXXXXXXX'

tofu plan
tofu apply

# Copy the app deployer token for the pipeline request below.
tofu output -raw project_deployer_tokens | jq -er '.["payments-team-A1"]'
```

The app account can now view and execute all pipelines in `dbdproj02` and use its configured templates, connectors, and secrets. Leave the setting `true` for routine updates.

Use the **app deployer token** to start a real run with `AllStages07`.

```bash
export APP_DB_DEPLOYER_TOKEN='sat.XXXXXXXXXXXXXXXXXXXX'
export PIPELINE_ID='TemplateTestNov20_v01'

curl --fail-with-body --request POST \
  "https://app.harness.io/pipeline/api/pipeline/execute/${PIPELINE_ID}/inputSetList?accountIdentifier=${HARNESS_ACCOUNT_ID}&orgIdentifier=senthilorg01&projectIdentifier=dbdproj02" \
  --header "x-api-key: ${APP_DB_DEPLOYER_TOKEN}" \
  --header 'Content-Type: application/json' \
  --data '{"inputSetReferences":["AllStages07"]}'
```

## Why the first RBAC apply uses false

On a clean setup, keep `allow_all_project_pipelines = false` so `RBAC/` can create `DbProvisioner`, its permissions, and the app deployer credentials. The DB stack then uses the `DbProvisioner` token to create the templates and pipeline. Set the flag to `true` after that apply succeeds, then reapply `RBAC/` with the bootstrap token to create the app and approver grants.

Harness validates named resource IDs when it creates a resource group. If the flag is `true` before the DB stack runs, these groups can fail with an invalid resource identifier error, and the role bindings that use them cannot be created.

| Resource group | What must exist first | Who uses the grant |
| --- | --- | --- |
| `DbProjectDeployerTemplates` | Org-level templates `FirstTimeSetupStage`, `PreviewAndApproveStage`, and `ApplyOrRollbackStage`. | The app deployer uses these templates during pipeline execution. |
| `DbApprovalPipelines` | The project pipeline listed in `approval_pipeline_ids`, `TemplateTestNov20_v01` in this setup. | The `DbDeploymentApprovers` group gets View access to the named pipeline. |

The app execution group selects all pipelines in `dbdproj02` by resource type, so it does not need a pipeline ID to exist. The app's named connector and secret grants also require their referenced resources to exist. Those are pre-existing org resources in this setup. Use the two-pass RBAC apply for clean builds and leave the flag `true` for routine updates.
