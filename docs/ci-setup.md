# CI setup (OIDC)

The `plan` and `compliance-scan` workflows authenticate to Azure with OpenID
Connect. No client secret is stored in GitHub. Both workflows are skipped until
the repository variables below exist, so CI stays green on a fresh fork.

## 1. Create the identity

```bash
SUB=$(az account show --query id -o tsv)
APP_ID=$(az ad app create --display-name gh-azure-soc2-terraform --query appId -o tsv)
az ad sp create --id "$APP_ID"
```

## 2. Trust this repository

```bash
REPO="elonmasai7/azure-soc2-terraform"

az ad app federated-credential create --id "$APP_ID" --parameters '{
  "name": "github-pull-request",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:'"$REPO"':pull_request",
  "audiences": ["api://AzureADTokenExchange"]
}'

az ad app federated-credential create --id "$APP_ID" --parameters '{
  "name": "github-main",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:'"$REPO"':ref:refs/heads/main",
  "audiences": ["api://AzureADTokenExchange"]
}'
```

## 3. Grant the least privilege each workflow needs

```bash
# Read the subscription (plan and Prowler)
az role assignment create --assignee "$APP_ID" --role Reader \
  --scope "/subscriptions/$SUB"

# Read and write Terraform state (plan takes a state lock)
az role assignment create --assignee "$APP_ID" --role "Storage Blob Data Contributor" \
  --scope "$(az storage account show -n <state-account> -g rg-tfstate-soc2 --query id -o tsv)"
```

The state account allows only the IP addresses you listed in `bootstrap/`.
GitHub-hosted runners use changing addresses, so either add the relevant ranges
deliberately or use a self-hosted runner with a fixed egress address.

## 4. Set repository variables

Settings, Secrets and variables, Actions, **Variables**:

| Variable                  | Value                                        |
|---------------------------|----------------------------------------------|
| `AZURE_CLIENT_ID`         | `$APP_ID` from step 1                        |
| `AZURE_TENANT_ID`         | `az account show --query tenantId -o tsv`    |
| `AZURE_SUBSCRIPTION_ID`   | `$SUB`                                       |
| `TFSTATE_RESOURCE_GROUP`  | `rg-tfstate-soc2`                            |
| `TFSTATE_STORAGE_ACCOUNT` | output `storage_account_name` from bootstrap |

These are identifiers, not secrets, so repository variables are appropriate.
