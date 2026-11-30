# SOC 2 control mapping

SOC 2 is an attestation report issued by a CPA firm about an organisation's
controls. This repository does not make anything SOC 2 compliant. It builds
technical safeguards that **support** common Trust Services Criteria and checks
them with an open-source scanner. Describe it as **SOC 2-aligned**.

| Safeguard (Terraform)                                         | Resource / setting                                              | Criteria supported |
|---------------------------------------------------------------|-----------------------------------------------------------------|--------------------|
| No public network path to storage                             | `public_network_access_enabled = false`, `network_rules` deny   | CC6.1, CC6.6       |
| No anonymous blob access                                      | `allow_nested_items_to_be_public = false`                       | CC6.1              |
| Identity-only access, no account keys                         | `shared_access_key_enabled = false`                             | CC6.1, CC6.3       |
| Encryption in transit                                         | `min_tls_version = "TLS1_2"`, `https_traffic_only_enabled`      | CC6.7              |
| Encryption at rest, with a second layer                       | Platform-managed keys, `infrastructure_encryption_enabled`      | CC6.1, CC6.7       |
| Recoverability of deleted data                                | Blob and container soft delete, versioning                      | A1.2, CC6.1        |
| Key Vault cannot be purged                                    | `purge_protection_enabled = true`                               | CC6.1, A1.2        |
| Least-privilege access to secrets                             | `rbac_authorization_enabled = true`                             | CC6.1, CC6.3       |
| Private network path only                                     | Private endpoints and private DNS for blob and Key Vault        | CC6.1, CC6.6       |
| Drift prevention and detection                                | Azure Policy assignments (Audit in dev, Deny in prod)           | CC6.1, CC7.1       |
| Default-deny inbound network boundary                         | NSG deny rules on the workload subnet                           | CC6.6              |
| Control-plane audit trail                                     | Activity Log to Log Analytics                                   | CC7.2              |
| Data-plane audit trail                                        | Blob and Key Vault diagnostic settings to Log Analytics         | CC7.2              |

## Account-level controls outside Terraform

- MFA on every human identity (covered by Step 1 of the build guide).
- A Cost Management budget alert.
- Access reviews, change management and incident response are organisational
  processes. Code cannot satisfy them.
