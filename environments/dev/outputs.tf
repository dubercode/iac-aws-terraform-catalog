
output "s3_buckets" {
  description = "Metadata for all S3 buckets created in this environment."

  value = {
    for key, bucket in module.s3_buckets : key => {
      name   = bucket.bucket_name
      id     = bucket.bucket_id
      arn    = bucket.bucket_arn
      region = bucket.bucket_region
    }
  }
}

