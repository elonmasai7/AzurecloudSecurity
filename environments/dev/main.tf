# The dev environment: only what differs from other environments is set here.
# Everything else is defined once in modules/baseline.
module "baseline" {
  source = "../../modules/baseline"

  subscription_id = var.subscription_id
  project_name    = "soc2"
  environment     = "dev"
  location        = var.location

  vnet_address_space               = ["10.10.0.0/16"]
  workload_subnet_prefixes         = ["10.10.1.0/24"]
  private_endpoint_subnet_prefixes = ["10.10.2.0/24"]

  log_retention_days                   = 90
  key_vault_soft_delete_retention_days = 7
  storage_replication_type             = "GRS"
  policy_effect                        = "Audit"
  export_activity_log                  = true

  extra_tags = var.extra_tags
}
