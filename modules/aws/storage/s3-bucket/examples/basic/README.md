# Basic S3 Bucket Example

This example demonstrates how to consume the reusable S3 bucket module.

## Features

- S3 bucket creation.
- Server-side encryption using SSE-S3.
- Bucket versioning enabled.
- S3 Block Public Access enabled.
- BucketOwnerEnforced object ownership.
- Standard resource tags.
- Deletion protection through Terraform lifecycle rules.

## Requirements

- Terraform >= 1.7.0
- AWS Provider >= 6.74.0, < 7.0.0
- AWS credentials with permissions to manage the required S3 resources.

## Usage

1. Copy the example variables file:

   ```bash
   cp terraform.tfvars.example terraform.tfvars