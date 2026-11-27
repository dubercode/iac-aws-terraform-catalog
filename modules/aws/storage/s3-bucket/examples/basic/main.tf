module "s3_bucket" {
  source = "../../"

  bucket_name = var.bucket_name
  project     = var.project
  environment = var.environment
  owner       = var.owner
  cost_center = var.cost_center

  versioning_enabled = true
  force_destroy      = false

  tags = {
    Purpose           = "module-example"
    DataClassification = "internal"
  }
}