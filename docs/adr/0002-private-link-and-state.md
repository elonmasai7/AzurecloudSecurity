# 2. Private Link for workloads, IP allow-list for state

Status: accepted

## Context
Storage and Key Vault must not be reachable from the internet. Terraform state
storage must be reachable from the operator or CI, which run outside the VNet.

## Decision
Workload storage and Key Vault disable their public endpoints and are reached
through private endpoints with private DNS. The state account in `bootstrap/` is
the one deliberate exception: public endpoint with default-deny network rules, an
explicit IP allow-list, Entra ID authentication only, versioning and a delete lock.

## Consequences
- The exception is small, documented and visible in the scanner skip comments.
- Moving CI onto self-hosted runners inside the VNet would let the state account
  also move to Private Link. That is the intended next step.
- Provisioning from outside the VNet cannot perform storage data-plane
  operations. The configuration therefore avoids them (for example the state
  container is created with `storage_account_id`).
