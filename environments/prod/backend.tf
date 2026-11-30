# Remote state. Values are supplied at init time from backend.hcl (git-ignored)
# so no environment-specific names live in version control.
# Create the state storage first with ../../bootstrap, then see README.
terraform {
  backend "azurerm" {}
}
