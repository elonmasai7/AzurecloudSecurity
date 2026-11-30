# Scan evidence

| Folder    | Contents                                                     |
|-----------|--------------------------------------------------------------|
| `before/` | Prowler output from the first scan, before any remediation   |
| `after/`  | Prowler output after fixes were applied through Terraform    |

Generate them with `make scan-before` and `make scan-after`, then run
`make summary` to get the number of failed checks fixed.

Review each report before committing it. Scan output contains your subscription
ID and resource names. Redact anything you do not want public.
