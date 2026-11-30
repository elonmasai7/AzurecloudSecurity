# 1. One baseline module, thin environments

Status: accepted

## Context
Two environments (dev and prod) must stay structurally identical, differing only
in retention, replication, address space and policy effect. Copying a root
module per environment lets them drift.

## Decision
All wiring, naming and tagging live in `modules/baseline`. Each directory under
`environments/` only sets the values that differ and configures the provider and
backend. Leaf modules know nothing about environments.

## Consequences
- A fix to the baseline reaches every environment in one change.
- Environment differences are visible in a single short `main.tf`.
- Leaf modules can be tested in isolation with a mocked provider.
