
variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string

  validation {
    condition = (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name)) &&
      !startswith(var.bucket_name, "xn--") &&
      !startswith(var.bucket_name, "sthree-") &&
      !endswith(var.bucket_name, "-s3alias") &&
      !endswith(var.bucket_name, "--ol-s3") &&
      !endswith(var.bucket_name, "--x-s3") &&
      !endswith(var.bucket_name, "--table-s3")
    )

    error_message = "The bucket name must follow S3 naming rules: 3-63 lowercase letters, numbers or hyphens, valid start/end characters, and no reserved prefixes or suffixes."
  }
}

variable "project" {
  description = "Project or platform identifier used for resource tagging."
  type        = string

  validation {
    condition     = length(trimspace(var.project)) > 0 && length(var.project) <= 256
    error_message = "project must be non-empty and contain at most 256 characters."
  }
}

variable "environment" {
  description = "Deployment environment, for example dev, qa or prod."
  type        = string

  validation {
    condition     = length(trimspace(var.environment)) > 0 && length(var.environment) <= 256
    error_message = "environment must be non-empty and contain at most 256 characters."
  }
}

variable "owner" {
  description = "Team or individual responsible for the bucket."
  type        = string

  validation {
    condition     = length(trimspace(var.owner)) > 0 && length(var.owner) <= 256
    error_message = "owner must be non-empty and contain at most 256 characters."
  }
}

variable "cost_center" {
  description = "Cost allocation identifier."
  type        = string

  validation {
    condition     = length(trimspace(var.cost_center)) > 0 && length(var.cost_center) <= 256
    error_message = "cost_center must be non-empty and contain at most 256 characters."
  }
}

variable "versioning_enabled" {
  description = "Whether S3 bucket versioning is enabled."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Allow Terraform to delete a bucket even when it contains objects. Keep false for production."
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "Optional customer-managed KMS key ARN. Null uses SSE-S3."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition = var.kms_key_arn == null ? true : can(regex(
      "^arn:[a-z0-9-]+:kms:[a-z0-9-]+:[0-9]{12}:key/[A-Za-z0-9-]+$",
      var.kms_key_arn
    ))

    error_message = "kms_key_arn must be null or a valid customer-managed KMS key ARN."
  }
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}

  validation {
    condition = (
      length(var.tags) <= 44 &&
      alltrue([
        for key, value in var.tags :
        length(trimspace(key)) > 0 &&
        length(key) <= 128 &&
        length(value) <= 256 &&
        !startswith(lower(key), "aws:")
      ])
    )

    error_message = "Additional tags must have non-empty keys, keys up to 128 characters, values up to 256 characters, no aws: prefix, and at most 44 entries."
  }
}

variable "lifecycle_rules" {
  description = "Optional lifecycle rules indexed by stable rule name."

  type = map(object({
    enabled                            = optional(bool, true)
    prefix                             = optional(string, "")
    expiration_days                    = optional(number)
    noncurrent_version_expiration_days = optional(number)
  }))

  default = {}

  validation {
    condition = alltrue([
      for rule_name, rule in var.lifecycle_rules :
      length(trimspace(rule_name)) > 0 &&
      length(rule_name) <= 255 &&
      (
        rule.expiration_days == null ||
        (
          rule.expiration_days >= 1 &&
          floor(rule.expiration_days) == rule.expiration_days
        )
      ) &&
      (
        rule.noncurrent_version_expiration_days == null ||
        (
          rule.noncurrent_version_expiration_days >= 1 &&
          floor(rule.noncurrent_version_expiration_days) == rule.noncurrent_version_expiration_days
        )
      ) &&
      (
        rule.expiration_days != null ||
        rule.noncurrent_version_expiration_days != null
      )
    ])

    error_message = "Each lifecycle rule must have a valid name, at least one expiration action, and positive whole-number expiration days."
  }
}
