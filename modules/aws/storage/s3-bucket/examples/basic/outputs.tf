output "bucket_name" {
  description = "Created S3 bucket name."
  value       = module.s3_bucket.bucket_name
}

output "bucket_arn" {
  description = "Created S3 bucket ARN."
  value       = module.s3_bucket.bucket_arn
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the S3 bucket."
  value       = module.s3_bucket.bucket_regional_domain_name
}