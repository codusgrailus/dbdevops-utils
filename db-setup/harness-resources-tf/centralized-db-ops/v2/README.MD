# Centralized Database DevOps

Replace the checkout and credentials paths with your local paths. The credentials script exports `HARNESS_ACCOUNT_ID` and the initial Account Admin `HARNESS_PLATFORM_API_KEY`. The example uses the service-account ID `ExampleDbAdmin`.

```bash
REPO_DIR="$HOME/path/to/dbdevops-utils"
DB_DEVOPS_V2="$REPO_DIR/db-setup/harness-resources-tf/centralized-db-ops/v2"
ACCOUNT_ADMIN_SETUP="$HOME/path/to/account-admin-credentials.sh"
TOKEN_DIR="$HOME/tmp/db-devops-v2"

# STEP 01
# ========

cd "$DB_DEVOPS_V2/01-db-admin"
source "$ACCOUNT_ADMIN_SETUP"
tofu apply
python3 export_tokens.py -o "$TOKEN_DIR"


# STEP 02
# ========

cd "$DB_DEVOPS_V2/02-db-accounts"
source "$TOKEN_DIR/db_admin_tokens.sh"
export HARNESS_PLATFORM_API_KEY="$ExampleDbAdmin"
tofu apply
python3 export_tokens.py -o "$TOKEN_DIR"


# STEP 03
# ========

cd "$DB_DEVOPS_V2/03-db-devops-resources"
source "$TOKEN_DIR/db_provisioner_tokens.sh"
tofu apply


# STEP 04
# ========

cd "$DB_DEVOPS_V2/04-app-access"
source "$TOKEN_DIR/db_admin_tokens.sh"
export HARNESS_PLATFORM_API_KEY="$ExampleDbAdmin"
tofu apply


echo "=========== triggering pipeline ============="
source "$TOKEN_DIR/db_deployer_tokens.sh"

# Replace these sample IDs with the IDs of your deployed resources.
ORG_ID=ExampleOrg
PIPELINE_ID=ExampleDbMigrationPipeline
PROJECT_ID=ExampleApp
INPUT_SET_ID=ExampleAppFlywayInputs
APP_DB_DEPLOYER_TOKEN="$ExampleAppDeployer"

curl --fail-with-body --request POST \
  "https://app.harness.io/pipeline/api/pipeline/execute/${PIPELINE_ID}/inputSetList?accountIdentifier=${HARNESS_ACCOUNT_ID}&orgIdentifier=${ORG_ID}&projectIdentifier=${PROJECT_ID}" \
  --header "x-api-key: ${APP_DB_DEPLOYER_TOKEN}" \
  --header 'Content-Type: application/json' \
  --data "{\"inputSetReferences\":[\"${INPUT_SET_ID}\"]}"
```
