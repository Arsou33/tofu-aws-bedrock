terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.5.0"
}

# Provider pour le compte principal (Identity Center, users)
provider "aws" {
  alias  = "principal"
  region = var.aws_region
}

# Provider pour le compte target (service accounts)
provider "aws" {
  alias  = "target"
  region = var.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${var.target_account_id}:role/OrganizationAccountAccessRole"
  }
}

module "bedrock_access" {
  source = "../.." # en dev, en local via le lien symbolique
  # en production, référencer une version taguée :
  # source = "git::https://<host>/<org>/tofu-aws-bedrock.git?ref=v1.0.0"

  providers = {
    aws.principal = aws.principal
    aws.target    = aws.target
  }

  target_account_id  = var.target_account_id
  bedrock_users      = var.bedrock_users
  bedrock_group_name = var.bedrock_group_name
  service_accounts   = var.service_accounts
  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}

output "bedrock_users" {
  value = module.bedrock_access.bedrock_users
}

output "service_accounts" {
  value = module.bedrock_access.service_accounts
}
