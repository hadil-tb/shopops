terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.60"
    }
  }
  backend "s3" {
    bucket       = "shopops-tfstate-637423405680"
    key          = "shopops/account-a/base/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

  provider "aws" {
    region = "us-east-1"
  }

  data "aws_caller_identity" "current" {}

  data "aws_availability_zones" "available" {
    state = "available"
  }

  locals {
    account_id = data.aws_caller_identity.current.account_id
    azs        = slice(data.aws_availability_zones.available.names, 0, 2)

    cluster_name = "eks-shopops"

    common_tags = {
      Project     = "ShopOps"
      Environment = "development"
      ManagedBy   = "Terraform"
    }
  }
