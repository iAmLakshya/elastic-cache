terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "eu-west-2"

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

variable "project_name" {
  type        = string
  description = "Project name"
}

variable "environment" {
  type        = string
  description = "Environment name"
}

module "bootstrap" {
  source = "../../../modules/bootstrap"

  project_name = var.project_name
  environment  = var.environment
}

output "bucket_name" {
  value       = module.bootstrap.bucket_name
  description = "S3 bucket name for Terraform state"
}

output "bucket_arn" {
  value       = module.bootstrap.bucket_arn
  description = "S3 bucket ARN for Terraform state"
}

output "bucket_region" {
  value       = module.bootstrap.bucket_region
  description = "S3 bucket region for backend configuration"
}

output "terraform_policy_json" {
  value       = module.bootstrap.terraform_policy_json
  description = "IAM policy document JSON for Terraform execution permissions"
}
