
# AWS S3 Bucket Terraform Module

Reusable Terraform module for provisioning secure, configurable, and production-oriented Amazon S3 buckets.

The module implements security controls by default, supports server-side encryption with SSE-S3 or SSE-KMS, enables versioning, and provides configurable lifecycle management.

## Features

- Secure S3 bucket provisioning.
- S3 Block Public Access enabled by default.
- Bucket ownership enforced through `BucketOwnerEnforced`.
- Server-side encryption:
  - SSE-S3 (`AES256`) by default.
  - SSE-KMS with a customer-managed KMS key.
- S3 Bucket Key enabled when SSE-KMS is configured.
- Versioning enabled by default.
- Configurable lifecycle rules.
- Protection against accidental deletion using `prevent_destroy`.
- `force_destroy` disabled by default.
- Standardized resource tagging.
- Input validation for bucket names, KMS ARNs, tags, and lifecycle rules.
- Terraform native tests using `mock_provider`.

## Requirements

| Name | Version |
|---|---|
| Terraform | >= 1.7.0 |
| AWS Provider | >= 6.74.0, < 7.0.0 |

The calling root module is responsible for configuring the AWS provider, credentials, region, and backend.

## Resources

| Resource | Purpose |
|---|---|
| `aws_s3_bucket.this` | Creates the S3 bucket |
| `aws_s3_bucket_ownership_controls.this` | Enforces bucket ownership |
| `aws_s3_bucket_public_access_block.this` | Blocks public access |
| `aws_s3_bucket_versioning.this` | Configures bucket versioning |
| `aws_s3_bucket_server_side_encryption_configuration.this` | Configures server-side encryption |
| `aws_s3_bucket_lifecycle_configuration.this` | Configures optional lifecycle rules |

The lifecycle configuration resource is created only when at least one lifecycle rule is supplied.

## Security Defaults

The module applies the following security controls:

| Control | Default |
|---|---|
| Public ACL blocking | Enabled |
| Public policy blocking | Enabled |
| Ignore public ACLs | Enabled |
| Restrict public buckets | Enabled |
| Object ownership | BucketOwnerEnforced |
| Versioning | Enabled |
| Encryption | SSE-S3 |
| Force destroy | Disabled |
| Deletion protection | Enabled |

### Encryption

By default, the module uses SSE-S3:

```hcl
kms_key_arn = null
```

This configures:

```hcl
sse_algorithm = "AES256"
```

To use a customer-managed AWS KMS key:

```hcl
kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
```

This configures:

```hcl
sse_algorithm     = "aws:kms"
kms_master_key_id = var.kms_key_arn
bucket_key_enabled = true
```

The KMS key must exist in the same AWS Region as the bucket. Its key policy and IAM permissions must allow the required operations.

The module validates the ARN structure but does not verify the existence, enabled status, or permissions of the KMS key.

### Deletion Protection

The bucket resource uses:

```hcl
lifecycle {
  prevent_destroy = true
}
```

This prevents Terraform from destroying the bucket through normal plans while the resource remains declared with this lifecycle rule.

`force_destroy` defaults to `false`, preventing Terraform from deleting non-empty buckets.

Note that `prevent_destroy` is a Terraform lifecycle safeguard, not an AWS-level deletion policy. Removing the resource configuration also removes this protection from Terraform's lifecycle evaluation.

## Usage

```hcl
module "artifacts_bucket" {
  source = "../../modules/aws/storage/s3-bucket"

  bucket_name = "company-dev-artifacts-123456789012"

  project     = "application-platform"
  environment = "dev"
  owner       = "platform-engineering"
  cost_center = "engineering"

  versioning_enabled = true
  force_destroy      = false

  kms_key_arn = null

  tags = {
    DataClassification = "internal"
    Application        = "artifacts-service"
  }

  lifecycle_rules = {
    expire_old_versions = {
      enabled                            = true
      prefix                             = ""
      noncurrent_version_expiration_days = 90
    }
  }
}
```

The calling root module must configure the AWS provider and authentication independently.

## Input Variables

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `bucket_name` | Globally unique S3 bucket name | `string` | — | Yes |
| `project` | Project or platform identifier | `string` | — | Yes |
| `environment` | Deployment environment | `string` | — | Yes |
| `owner` | Responsible team or individual | `string` | — | Yes |
| `cost_center` | Cost allocation identifier | `string` | — | Yes |
| `versioning_enabled` | Enables bucket versioning | `bool` | `true` | No |
| `force_destroy` | Allows deletion of non-empty buckets | `bool` | `false` | No |
| `kms_key_arn` | Customer-managed KMS key ARN; null uses SSE-S3 | `string` | `null` | No |
| `tags` | Additional resource tags | `map(string)` | `{}` | No |
| `lifecycle_rules` | Lifecycle rules indexed by stable rule name | `map(object)` | `{}` | No |

### Lifecycle Rule Attributes

| Attribute | Description | Default |
|---|---|---|
| `enabled` | Enables or disables the rule | `true` |
| `prefix` | Object key prefix filter | `""` |
| `expiration_days` | Expiration period for current objects | `null` |
| `noncurrent_version_expiration_days` | Expiration period for noncurrent versions | `null` |

Each lifecycle rule must define at least one expiration action. Expiration values must be positive whole numbers of days.

## Outputs

| Name | Description |
|---|---|
| `bucket_id` | S3 bucket ID |
| `bucket_arn` | S3 bucket ARN |
| `bucket_name` | S3 bucket name |
| `bucket_region` | AWS Region |
| `bucket_domain_name` | Regional bucket domain name (legacy output name) |
| `bucket_regional_domain_name` | Regional bucket domain name |

## Testing

The module uses Terraform native testing with `mock_provider`.

Run the test suite:

```bash
terraform init -backend=false

terraform validate

terraform test
```

Tests cover:

- Default SSE-S3 encryption.
- SSE-KMS encryption.
- S3 Bucket Key behavior.
- Invalid KMS ARN rejection.
- Reserved S3 bucket name rejection.
- Reserved AWS tag prefix rejection.
- Invalid lifecycle expiration rejection.
- Valid lifecycle configuration.

The tests use mocked AWS provider behavior and do not provision real AWS infrastructure.

## Operational Considerations

- S3 bucket names are globally unique within the AWS partition.
- SSE-KMS requires a valid customer-managed KMS key and appropriate permissions.
- Versioning can increase storage costs because previous object versions are retained.
- Lifecycle policies should be aligned with data retention and compliance requirements.
- Expiring current objects in a versioned bucket does not automatically remove noncurrent versions.
- `prevent_destroy` does not replace AWS backup, retention, or recovery policies.
- Changes to encryption, lifecycle, versioning, and bucket policies should be reviewed through Terraform plans before applying.

## Design Principles

This module follows these principles:

- Secure defaults.
- Least privilege.
- Reusability and composability.
- Explicit configuration.
- Stable resource identities.
- Separation between reusable modules and environment-specific configuration.
- Automated validation and testing.

## License

This module is part of the `iac-aws-terraform-catalog` repository.
