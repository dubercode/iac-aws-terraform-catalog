variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform remote state."
  type        = string

  validation {
    condition     = length(var.state_bucket_name) >= 3 && length(var.state_bucket_name) <= 63
    error_message = "The S3 bucket name must contain between 3 and 63 characters."
  }
}

variable "aws_region" {
  description = "AWS Region."
  type        = string
  default     = "us-east-1"
}
