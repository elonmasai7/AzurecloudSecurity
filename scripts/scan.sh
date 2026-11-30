#!/usr/bin/env bash
#
# Run a Prowler SOC 2 scan against an Azure subscription and store the output
# under reports/<label>/ so BEFORE and AFTER evidence can be compared.
#
# Usage:
#   scripts/scan.sh <label> [subscription_id]
#   scripts/scan.sh before
#   scripts/scan.sh after 00000000-0000-0000-0000-000000000000
#
# The subscription ID may also come from AZURE_SUBSCRIPTION_ID, or from the
# currently selected `az` subscription.

set -euo pipefail

readonly FRAMEWORK="soc2_azure"
readonly REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

label="${1:-}"
[[ "${label}" =~ ^(before|after)$ ]] || die "label must be 'before' or 'after' (usage: $0 <label> [subscription_id])"

command -v az >/dev/null      || die "Azure CLI (az) not found. Install it first."
command -v prowler >/dev/null || die "Prowler not found. Install it with: pip install prowler"

az account show >/dev/null 2>&1 || die "not signed in. Run: az login"

subscription_id="${2:-${AZURE_SUBSCRIPTION_ID:-$(az account show --query id -o tsv)}}"
out_dir="${REPO_ROOT}/reports/${label}"

mkdir -p "${out_dir}"
printf 'Scanning subscription %s against %s -> %s\n' "${subscription_id}" "${FRAMEWORK}" "${out_dir}"

# Prowler exits with code 3 when it completes and finds failed checks. That is
# a valid result for this workflow, so only other non-zero codes are errors.
set +e
prowler azure \
  --az-cli-auth \
  --subscription-ids "${subscription_id}" \
  --compliance "${FRAMEWORK}" \
  --output-directory "${out_dir}"
rc=$?
set -e

if [[ ${rc} -ne 0 && ${rc} -ne 3 ]]; then
  die "prowler failed with exit code ${rc}"
fi

printf '\nDone. Next: make summary\n'
