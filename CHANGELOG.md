# Changelog

All notable changes are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [2.0.0]

### Added
- `modules/private-endpoint` and private DNS zones: storage (blob) and Key Vault
  are reachable only over Private Link.
- `modules/policy`: Azure Policy guardrails (built-in definitions) at resource
  group scope, Audit in dev and Deny in prod.
- `modules/baseline`: single composition of all modules, reused by every environment.
- `environments/prod` alongside `environments/dev`, as thin wrappers over the baseline.
- `bootstrap/`: remote state storage with Entra-ID-only access, IP allow-list,
  versioning and a delete lock.
- Native Terraform tests (`terraform test`, mocked provider) for the networking,
  storage, key-vault and policy modules.
- GitHub Actions: matrix validate and test jobs, OIDC-authenticated plan on pull
  requests, scheduled Prowler SOC 2 scan with evidence artifact.
- Governance: CODEOWNERS, Dependabot, issue and pull request templates,
  CONTRIBUTING, SECURITY, architecture decision records.
- `maintainer` resource tag.
- Audit logging for the Terraform state storage account.

### Changed
- Remote backend is now the default; local state is no longer used by environments.
- Dev storage replication is GRS, matching prod.

## [1.0.0]

### Added
- Initial baseline: VNet, NSG, hardened storage account, Key Vault, Log Analytics,
  Activity Log export, Prowler wrapper, Checkov and TFLint configuration.
