# Security policy

Maintainer: [@elonmasai7](https://github.com/elonmasai7)

## Reporting a vulnerability

Please report vulnerabilities **privately** through GitHub:
<https://github.com/elonmasai7/azure-soc2-terraform/security/advisories/new>

Do not open a public issue for a security problem. Include what you found, how
to reproduce it, and the impact you expect. You can expect an acknowledgement
and a plan for remediation or a reasoned decision not to act.

## Scope

In scope: the Terraform modules, scripts and workflows in this repository,
including insecure defaults and anything that could leak credentials or state.

Out of scope: vulnerabilities in Azure, Terraform, Prowler or other upstream
tools. Report those to their maintainers.

## Handling secrets

This repository must never contain secrets, state files or `.tfvars`. If you
find any, report them as above so they can be rotated and removed from history.
