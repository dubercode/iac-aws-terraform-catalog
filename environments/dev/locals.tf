
locals {
  # Define the buckets required by this environment.
  # Each map key becomes a stable Terraform module instance key.
  bucket_definitions = {
    tfstate = {
      purpose            = "tfstate"
      versioning_enabled = true
      force_destroy      = false
      kms_key_arn        = null

      lifecycle_rules = {}

      tags = {
        DataClassification = "confidential"
      }
    }

    artifacts = {
      purpose            = "artifacts"
      versioning_enabled = true
      force_destroy      = false
      kms_key_arn        = null

      lifecycle_rules = {
        expire_old_versions = {
          enabled                            = true
          prefix                             = ""
          noncurrent_version_expiration_days = 90
        }
      }

      tags = {
        DataClassification = "internal"
      }
    }

    logs = {
      purpose            = "logs"
      versioning_enabled = true
      force_destroy      = false
      kms_key_arn        = null

      lifecycle_rules = {}

      tags = {
        DataClassification = "internal"
      }
    }
  }

  # Generate globally unique names using account and region context.
  buckets = {
    for key, bucket in local.bucket_definitions : key => merge(bucket, {
      bucket_name = lower(join("-", [
        var.organization,
        var.system,
        var.environment,
        bucket.purpose,
        data.aws_caller_identity.current.account_id,
        data.aws_region.current.region
      ]))
    })
  }
}
