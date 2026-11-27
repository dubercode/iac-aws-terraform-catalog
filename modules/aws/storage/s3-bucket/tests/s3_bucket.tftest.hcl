
mock_provider "aws" {}

variables {
  bucket_name = "company-dev-artifacts-123456789012"
  project     = "terraform-catalog"
  environment = "dev"
  owner       = "platform"
  cost_center = "engineering"
}

run "sse_s3_default_encryption" {
  command = plan

  assert {
    condition = (
      one(aws_s3_bucket_server_side_encryption_configuration.this.rule)
      .apply_server_side_encryption_by_default[0].sse_algorithm == "AES256"
    )
    error_message = "The bucket must use SSE-S3 when no KMS key is provided."
  }

  assert {
    condition = (
      one(aws_s3_bucket_server_side_encryption_configuration.this.rule)
      .bucket_key_enabled == false
    )
    error_message = "S3 Bucket Key must be disabled when using SSE-S3."
  }
}

run "sse_kms_encryption" {
  command = plan

  variables {
    kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  }

  assert {
    condition = (
      one(aws_s3_bucket_server_side_encryption_configuration.this.rule)
      .apply_server_side_encryption_by_default[0].sse_algorithm == "aws:kms"
    )
    error_message = "The bucket must use SSE-KMS when a KMS key ARN is provided."
  }

  assert {
    condition = (
      one(aws_s3_bucket_server_side_encryption_configuration.this.rule)
      .apply_server_side_encryption_by_default[0].kms_master_key_id == var.kms_key_arn
    )
    error_message = "The configured KMS key ARN must be assigned to the bucket."
  }

  assert {
    condition = (
      one(aws_s3_bucket_server_side_encryption_configuration.this.rule)
      .bucket_key_enabled == true
    )
    error_message = "S3 Bucket Key must be enabled when using SSE-KMS."
  }
}

run "reject_invalid_kms_arn" {
  command = plan

  variables {
    kms_key_arn = "not-a-valid-kms-arn"
  }

  expect_failures = [
    var.kms_key_arn
  ]
}

//Rechazar nombres S3 reservados
run "reject_reserved_bucket_name" {
  command = plan

  variables {
    bucket_name = "company-data--x-s3"
  }

  expect_failures = [
    var.bucket_name
  ]
}
// Rechazar tags inválidos
run "reject_reserved_tag_prefix" {
  command = plan

  variables {
    tags = {
      "aws:managed" = "true"
    }
  }

  expect_failures = [
    var.tags
  ]
}

//Rechazar expiraciones fraccionarias
run "reject_fractional_lifecycle_days" {
  command = plan

  variables {
    lifecycle_rules = {
      invalid_expiration = {
        enabled         = true
        prefix          = "logs/"
        expiration_days = 30.5
      }
    }
  }

  expect_failures = [
    var.lifecycle_rules
  ]
}
//Aceptar una regla lifecycle válida
run "accept_valid_lifecycle_rule" {
  command = plan

  variables {
    lifecycle_rules = {
      expire_old_versions = {
        enabled                            = true
        prefix                             = "logs/"
        noncurrent_version_expiration_days = 90
      }
    }
  }

  assert {
    condition     = length(aws_s3_bucket_lifecycle_configuration.this) == 1
    error_message = "A valid lifecycle rule must create one lifecycle configuration."
  }
}