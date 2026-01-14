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

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [module.security_group.vpc_id]
  }
}

module "elasticache" {
  source = "../../../modules/elasticache"

  replication_group_id = "${var.project_name}-${var.environment}-redis"
  description          = "Redis cache for ${var.project_name} ${var.environment}"
  security_group_ids   = [module.security_group.security_group_id]
  subnet_ids           = data.aws_subnets.default.ids
  auth_token           = module.secrets.password
}
