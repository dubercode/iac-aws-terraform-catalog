variable "aws_region" {
  description = "AWS region where the S3 bucket will be deployed."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string
}

variable "project" {
  description = "Project identifier."
  type        = string
  default     = "s3-module-example"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Resource owner."
  type        = string
  default     = "platform"
}

variable "cost_center" {
  description = "Cost allocation identifier."
  type        = string
  default     = "engineering"
}