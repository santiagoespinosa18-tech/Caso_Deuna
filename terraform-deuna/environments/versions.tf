terraform {

  required_version = ">= 1.6.0, < 2.0.0"
  required_providers {

    aws = {
      source = "hashicorp/aws", version = "~> 5.0"
    }
    random = {
      source = "hashicorp/random", version = "~> 3.6"
    }

  }
  # Configurar el backend S3 según docs/state.md; el bucket debe existir antes de init.
  backend "s3" {
  }
}

provider "aws" {

  region = var.aws_region
  default_tags {
    tags = var.tags
  }
}
