terraform {
  required_version = ">= 1.11"

  # The bucket this root manages. `make state-bucket` creates it before the first init.
  backend "s3" {
    bucket       = "jaywithers-tfstate"
    key          = "aws-landingzone/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # Exact, from before HashiCorp's breach on 2026-12-05: factory's docs/delivery.md.
      version = "6.74.0"
    }
  }
}

provider "aws" {
  region = var.region
  # Refuses to run while signed in to any other account.
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = { managed-by = "terraform" }
  }
}
