terraform {
  backend "s3" {
    bucket       = "dubercoder-iac-terraform-state"
    key          = "aws/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
    // profile      = "iac-terraform-dev"
  }
}