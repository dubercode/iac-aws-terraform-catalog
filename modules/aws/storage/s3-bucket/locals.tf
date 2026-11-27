
locals {
  # Standard tags enforced by the module.
  # These values take precedence over user-provided tags.
  standard_tags = {
    Name        = var.bucket_name
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    CostCenter  = var.cost_center
    ManagedBy   = "Terraform"
  }

  tags = merge(
    var.tags,
    local.standard_tags
  )
}
