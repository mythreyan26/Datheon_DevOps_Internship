locals {
  localstack_url = "http://localhost:4566"
}

provider "aws" {
  region = var.aws_region

  # These only switch on when use_localstack = true
  access_key                  = var.use_localstack ? "test" : null
  secret_key                  = var.use_localstack ? "test" : null
  skip_credentials_validation = var.use_localstack
  skip_metadata_api_check     = var.use_localstack
  s3_use_path_style           = var.use_localstack

  endpoints {
    ec2      = var.use_localstack ? local.localstack_url : null
    elbv2    = var.use_localstack ? local.localstack_url : null
    s3       = var.use_localstack ? local.localstack_url : null
    sts      = var.use_localstack ? local.localstack_url : null
    dynamodb = var.use_localstack ? local.localstack_url : null
  }

  default_tags {
    tags = {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
