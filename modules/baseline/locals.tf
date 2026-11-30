locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Storage names allow lowercase alphanumerics only, max 24 characters.
  storage_account_name = substr("st${var.project_name}${var.environment}${random_string.suffix.result}", 0, 24)
  key_vault_name       = substr("kv-${local.name_prefix}-${random_string.suffix.result}", 0, 24)

  tags = merge(
    {
      project          = var.project_name
      environment      = var.environment
      managed_by       = "terraform"
      maintainer       = var.maintainer
      compliance_scope = "soc2-aligned"
    },
    var.extra_tags,
  )
}
