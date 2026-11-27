
provider "aws" {
  region = var.aws_region

  # Prevent accidental operations against another AWS account.
  allowed_account_ids = ["116981800139"]


  default_tags {
    tags = {
      Project     = "iac-aws-terraform-catalog"
      Environment = "dev"
      ManagedBy   = "Terraform"
      Owner       = "PlatformEngineering"
    }
  }
}
