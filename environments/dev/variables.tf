
variable "organization" {
  description = "Organization identifier used in resource naming."
  type        = string
  default     = "dubercoder"
}

variable "system" {
  description = "System or platform identifier."
  type        = string
  default     = "iac"
}

variable "project" {
  description = "Project name used for resource tagging."
  type        = string
  default     = "terraform-catalog"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Responsible team."
  type        = string
  default     = "platform"
}

variable "cost_center" {
  description = "Cost allocation identifier."
  type        = string
  default     = "engineering"
}

variable "aws_region" {
  description = "AWS Region."
  type        = string
  default     = "us-east-1"
}


