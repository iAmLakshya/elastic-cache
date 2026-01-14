terraform {
  backend "s3" {
    key          = "dev/main/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
    encrypt      = true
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

module "security_group" {
  source = "../../../modules/security-group"

  name = "${var.project_name}-${var.environment}-redis-sg"
}

module "secrets" {
  source = "../../../modules/secrets"

  secret_name = "${var.project_name}-${var.environment}-redis-auth"
}
