# 3. Azure Policy: audit in dev, deny in prod

Status: accepted

## Context
Terraform sets the secure state, but changes made in the portal can drift from
it. A scan finds drift after the fact; policy can prevent it.

## Decision
Four Microsoft built-in policies are assigned at resource group scope: storage
public network access disabled, storage secure transfer, Key Vault purge
protection, Key Vault soft delete. The effect is `Audit` in dev and `Deny` in
prod. Assignments are created after the resources, so a Deny effect cannot block
the first deployment.

## Consequences
- Resource group scope limits the blast radius to this project's resources.
- Promoting dev to Deny is a one-line change once the audit results are clean.
- Policy complements the Prowler scan; it does not replace it.
