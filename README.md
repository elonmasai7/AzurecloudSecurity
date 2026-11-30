# azure-soc2-terraform

[![ci](https://github.com/elonmasai7/azure-soc2-terraform/actions/workflows/ci.yml/badge.svg)](https://github.com/elonmasai7/azure-soc2-terraform/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Azure infrastructure defined in Terraform, hardened toward SOC 2 criteria,
guarded by Azure Policy, scanned with [Prowler](https://github.com/prowler-cloud/prowler),
and verified in CI. The BEFORE and AFTER scan reports are the evidence.

**Maintainer:** [@elonmasai7](https://github.com/elonmasai7)

> **Scope note.** This is **SOC 2-aligned**, not SOC 2 compliant. SOC 2 is an
> audit report issued by a CPA firm. This project builds and checks the technical
> controls behind it. See [docs/control-mapping.md](docs/control-mapping.md).

## What it builds

| Component        | Hardening                                                                   |
|------------------|-----------------------------------------------------------------------------|
| Network          | VNet, workload and private endpoint subnets, default-deny NSG, private DNS  |
| Storage account  | No public access, Private Link, TLS 1.2+, no shared keys, soft delete, versioning |
| Key Vault        | Purge protection, RBAC authorisation, no public endpoint, Private Link      |
| Logging          | Log Analytics receiving Activity Log, blob, queue and Key Vault audit logs  |
| Azure Policy     | Four built-in guardrails: Audit in dev, Deny in prod                        |
| Remote state     | Entra-ID-only storage, IP allow-list, versioned, delete-locked              |

Diagram and design decisions: [docs/architecture.md](docs/architecture.md) and
[docs/adr](docs/adr).

## Repository layout

```
.
├── bootstrap/            # one-off remote state storage
├── environments/
│   ├── dev/              # thin wrapper over modules/baseline
│   └── prod/
├── modules/
│   ├── baseline/         # composition of everything below
│   ├── networking/
│   ├── storage/
│   ├── key-vault/
│   ├── private-endpoint/
│   ├── monitoring/
│   └── policy/
├── scripts/              # scan.sh, summarize.py
├── reports/              # BEFORE / AFTER scan evidence
├── docs/                 # architecture, control mapping, CI setup, ADRs
└── .github/              # workflows, CODEOWNERS, Dependabot, templates
```

## Prerequisites

| Tool                                                              | Version |
|-------------------------------------------------------------------|---------|
| [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) | current |
| [Terraform](https://developer.hashicorp.com/terraform/install)    | >= 1.6  |
| Python and `pip` (for Prowler)                                    | >= 3.9  |
| [Prowler](https://github.com/prowler-cloud/prowler)               | current |

Optional, for local checks: `tflint`, `checkov`, `pre-commit`.

Your identity needs **Owner** (or Contributor plus User Access Administrator)
on the subscription: the project creates role assignments, policy assignments
and a subscription-level diagnostic setting.

## Quick start

### 1. Create the remote state (once)

```bash
az login
cp bootstrap/terraform.tfvars.example bootstrap/terraform.tfvars
# set subscription_id and allowed_ip_addresses (your public IP: curl -s https://api.ipify.org)

make bootstrap
terraform -chdir=bootstrap output -raw backend_hcl
```

### 2. Configure an environment

```bash
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
cp environments/dev/backend.hcl.example      environments/dev/backend.hcl
# edit both: subscription_id, and the storage account name from step 1
```

### 3. Deploy

```bash
make plan            # ENV=dev by default; read the plan
make apply
```

Use `ENV=prod` for production. `dev` and `prod` both export the subscription
Activity Log by default. If they share a subscription, set
`export_activity_log = false` in one of them.

## The scan, fix, rescan workflow

```bash
make scan-before     # Prowler SOC 2 scan -> reports/before/
# fix findings in Terraform, never in the portal
make plan && make apply
make scan-after      # -> reports/after/
make summary         # failed checks fixed, for the resume line
```

Prowler needs read access to the subscription. If a check reports a missing
permission, grant your user the **Reader** role.

## Quality gates

```bash
make check           # fmt-check, validate (all stacks), module tests, TFLint, Checkov
```

| Gate                 | What it proves                                                    |
|----------------------|-------------------------------------------------------------------|
| `terraform fmt`      | Consistent formatting                                             |
| `terraform validate` | Every stack is syntactically and type correct                     |
| `terraform test`     | Security settings hold, and invalid inputs are rejected (mocked provider) |
| TFLint               | Provider-aware lint rules and naming conventions                  |
| Checkov              | Static security analysis, with every skip justified               |

CI runs all of these on every push and pull request. Two further workflows
activate once you configure OIDC ([docs/ci-setup.md](docs/ci-setup.md)): a
speculative `plan` on pull requests and a weekly Prowler scan that uploads the
report as an artifact.

## Operational notes

- **Key Vault after destroy.** Purge protection keeps a deleted vault and its
  name reserved for the retention period. The random name suffix means a
  re-deploy will not collide.
- **Private endpoints and your laptop.** Storage and Key Vault have no public
  endpoint, so their data planes are reachable only from inside the VNet.
  Management-plane changes (everything Terraform does here) work from anywhere.
  If `apply` fails with a `403` while reading storage data-plane properties,
  check the azurerm provider documentation for your pinned version: recent 4.x
  releases provide a `features { storage { data_plane_available = false } }`
  option for exactly this case.
- **No storage account keys.** Shared-key authorisation is disabled; access is
  Entra ID only. Grant yourself a *Storage Blob Data* role to read or write data.
- **Key Vault access.** In RBAC mode nobody has data access by default. The
  deployer gets *Key Vault Administrator* (disable with
  `grant_deployer_key_vault_admin = false`).
- **Policy in prod is Deny.** Portal changes that weaken a guardrail are blocked.
  Change the setting in Terraform instead.
- **Cost.** Private endpoints, Log Analytics ingestion and GRS storage are the
  main charges. Tear down with `make destroy` (and `ENV=prod make destroy`).
  Destroying `bootstrap/` requires `enable_resource_lock = false` first.
- **Never commit** `*.tfstate`, `*.tfvars`, `backend.hcl` or keys. `.gitignore`
  covers them. Commit `.terraform.lock.hcl` after the first `terraform init`.

## Roadmap

- Move CI to self-hosted runners in the VNet so the state account can use Private Link.
- Customer-managed keys for storage encryption.
- Management group scope policy initiative for multi-subscription use.

## Maintainer and contributing

Maintained by [@elonmasai7](https://github.com/elonmasai7). Read
[CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request, and report
vulnerabilities privately as described in [SECURITY.md](SECURITY.md).

## License

MIT. See [LICENSE](LICENSE).
