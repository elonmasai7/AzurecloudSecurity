## What and why

<!-- What does this change, and what problem does it solve? -->

## Checklist

- [ ] `make check` passes locally
- [ ] `make plan` reviewed for every affected environment
- [ ] New or changed variables have a description, type and validation
- [ ] Behaviour changes have a test in `modules/<name>/tests/`
- [ ] Any new Checkov skip is justified in `.checkov.yaml`
- [ ] `CHANGELOG.md` updated
- [ ] No state files, `.tfvars`, keys or scan reports with sensitive data included
