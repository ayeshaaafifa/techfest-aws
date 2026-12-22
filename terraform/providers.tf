terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Bucket ka naam "terraform init -backend-config" se diya jata hai
  backend "s3" {
    key          = "techfest/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "techfest"
      ManagedBy = "terraform"
    }
  }
}
