# Developer entry points. Run `make help` for the list.

ENV      ?= dev
TF       := terraform -chdir=environments/$(ENV)
PLANFILE := tfplan

ENVIRONMENTS := dev prod
STACKS       := bootstrap $(addprefix environments/,$(ENVIRONMENTS))
TESTED_MODS  := networking storage key-vault policy

.DEFAULT_GOAL := help
.PHONY: help fmt fmt-check validate test lint security check \
        bootstrap init plan apply destroy scan-before scan-after summary

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Quality

fmt: ## Format all Terraform files
	terraform fmt -recursive

fmt-check: ## Fail if any file is not formatted
	terraform fmt -check -recursive -diff

validate: ## Validate every stack (no backend or credentials needed)
	@for s in $(STACKS); do \
	  echo "==> validate $$s"; \
	  terraform -chdir=$$s init -backend=false -input=false >/dev/null && \
	  terraform -chdir=$$s validate || exit 1; \
	done

test: ## Run native Terraform tests for the modules (mocked provider)
	@for m in $(TESTED_MODS); do \
	  echo "==> test modules/$$m"; \
	  terraform -chdir=modules/$$m init -backend=false -input=false >/dev/null && \
	  terraform -chdir=modules/$$m test || exit 1; \
	done

lint: ## Run TFLint on the repo and all modules
	tflint --init
	tflint --recursive

security: ## Run Checkov static analysis
	checkov --config-file .checkov.yaml

check: fmt-check validate test lint security ## Run every static check (what CI runs)

##@ Deploy

bootstrap: ## Create the remote state storage (run once, local state)
	terraform -chdir=bootstrap init
	terraform -chdir=bootstrap apply

init: ## Initialise ENV against the remote backend (needs backend.hcl)
	$(TF) init -backend-config=backend.hcl

plan: init ## Create an execution plan for ENV
	$(TF) plan -out=$(PLANFILE)

apply: ## Apply the saved plan for ENV (run `make plan` first)
	$(TF) apply $(PLANFILE)

destroy: ## Destroy all resources in ENV
	$(TF) destroy

##@ Evidence

scan-before: ## Prowler SOC 2 scan, stored in reports/before
	scripts/scan.sh before

scan-after: ## Prowler SOC 2 scan, stored in reports/after
	scripts/scan.sh after

summary: ## Compare BEFORE and AFTER scan results
	scripts/summarize.py
