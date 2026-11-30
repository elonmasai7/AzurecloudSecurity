# Contributing

Maintainer: [@elonmasai7](https://github.com/elonmasai7)

## Workflow

1. Fork and create a branch from `main`.
2. Make a focused change. One concern per pull request.
3. Run `make check` (format, validate, module tests, TFLint, Checkov).
4. Run `make plan` for every environment the change touches and read the plan.
5. Open a pull request. CI must pass and the maintainer must approve.

Install the hooks once with `pre-commit install` to catch formatting and
secrets before they reach a commit.

## Standards

- **Modules are small and single-purpose.** Inputs and outputs are explicit.
  Naming, tagging and wiring belong in `modules/baseline`, not in leaf modules.
- **Every variable** has a `description` and a `type`, and a `validation` block
  wherever Azure imposes a constraint.
- **Every behaviour change** has a test in `modules/<name>/tests/`.
- **Secure by default.** Do not add a toggle that weakens a control. If a
  control must be relaxed, open an issue and record the decision in an ADR.
- **Checkov skips need a reason** written next to the skip. Unexplained skips
  are rejected.
- **Commit messages** follow [Conventional Commits](https://www.conventionalcommits.org/)
  (`feat:`, `fix:`, `docs:`, `ci:`, `refactor:`).
- **Never commit** state files, `.tfvars`, `backend.hcl`, keys, or scan reports
  that contain sensitive identifiers.

## Architecture decisions

Significant decisions are recorded in [docs/adr](docs/adr). Add a new numbered
record when you change something that a future maintainer would otherwise have
to reverse-engineer.
