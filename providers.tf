terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  backend "s3" {
    bucket       = "eks-cluster-akuphe-bucket"
    region       = "us-east-1"
    key          = "infra-automation-eks/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.69.1, < 7.0.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
