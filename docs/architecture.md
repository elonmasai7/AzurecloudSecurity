# Architecture

Everything for an environment lives in one resource group. Log Analytics is the
central audit sink. Storage and Key Vault have no public endpoint and are reached
over Private Link. Azure Policy keeps the secure state from drifting.

```mermaid
flowchart TB
  subgraph SUB["Azure subscription"]
    AL["Activity Log"]
    subgraph RG["Resource group: rg-soc2-env"]
      LAW["Log Analytics workspace"]
      POL["Azure Policy guardrails<br/>Audit (dev) / Deny (prod)"]
      subgraph VNET["VNet"]
        WL["Workload subnet"]
        PES["Private endpoint subnet"]
        NSG["NSG: deny all inbound"]
        NSG --- WL
        NSG --- PES
      end
      DNS["Private DNS zones<br/>blob, vaultcore"]
      ST["Storage account<br/>no public access, TLS 1.2, no shared keys"]
      KV["Key Vault<br/>purge protection, RBAC"]
      PES -->|private endpoint| ST
      PES -->|private endpoint| KV
      DNS -.resolves.-> PES
    end
  end
  AL -->|diagnostic setting| LAW
  ST -->|blob and queue audit logs| LAW
  KV -->|audit logs| LAW
  POL -.governs.-> ST
  POL -.governs.-> KV

  subgraph STATE["rg-tfstate-soc2 (bootstrap)"]
    TFS["State storage<br/>IP allow-list, Entra ID only, versioned, locked"]
  end
```

## Repository layout

| Path                      | Responsibility                                              |
|---------------------------|-------------------------------------------------------------|
| `bootstrap/`              | One-off remote state storage (local state)                  |
| `environments/dev, prod`  | Thin wrappers: provider, backend, environment-specific values|
| `modules/baseline`        | Composition: wires every module, owns names and tags        |
| `modules/networking`      | VNet, two subnets, default-deny NSG, private DNS zones      |
| `modules/storage`         | Hardened storage account, blob and queue audit logging      |
| `modules/key-vault`       | Key Vault, RBAC admin assignment, audit logging             |
| `modules/private-endpoint`| Generic private endpoint plus DNS registration              |
| `modules/monitoring`      | Log Analytics workspace and Activity Log export             |
| `modules/policy`          | Azure Policy built-in assignments                           |
| `scripts/`                | Prowler wrapper and BEFORE/AFTER summariser                 |
| `docs/adr/`               | Architecture decision records                               |

## Design decisions

Recorded in [docs/adr](adr). In brief:

- One baseline module; environments only state what differs.
- Private Link for workloads; the state account is the single documented exception.
- Policy is Audit in dev and Deny in prod, scoped to the resource group.
- Secure settings are fixed in the modules, not exposed as toggles.
- Names for globally unique resources carry a random suffix, which also avoids
  collisions with soft-deleted Key Vaults after a destroy.
