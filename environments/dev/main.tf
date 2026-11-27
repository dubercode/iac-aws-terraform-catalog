
data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

module "s3_buckets" {
  source = "../../modules/aws/storage/s3-bucket"

  # One module instance per entry in local.buckets.
  for_each = local.buckets

  bucket_name = each.value.bucket_name

  project     = var.project
  environment = var.environment
  owner       = var.owner
  cost_center = var.cost_center

  versioning_enabled = each.value.versioning_enabled
  force_destroy      = each.value.force_destroy

  kms_key_arn = each.value.kms_key_arn

  lifecycle_rules = each.value.lifecycle_rules

  tags = each.value.tags
}
