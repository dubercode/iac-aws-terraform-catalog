module "terraform_state" {
  source = "../../modules/aws/storage/s3-bucket"

  bucket_name = var.state_bucket_name

  # Required metadata
  environment = "bootstrap"
  cost_center = "platform-engineering"
  owner       = "devops"
  project     = "iac-aws-terraform-catalog"

  tags = {
    Name        = var.state_bucket_name
    Environment = "bootstrap"
    ManagedBy   = "Terraform"
    Purpose     = "Terraform Remote State"
  }
}