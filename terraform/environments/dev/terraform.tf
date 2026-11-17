// https://github.com/floci-io/floci/blob/main/docs/getting-started/terraform.md

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region     = "us-east-1"
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    ec2                  = "http://localhost:4566"
    secretsmanager       = "http://localhost:4566"
    s3                   = "http://localhost:4566"
    sns                  = "http://localhost:4566"
    sqs                  = "http://localhost:4566"
    ssm                  = "http://localhost:4566"
    eks                  = "http://localhost:4566"
    iam                  = "http://localhost:4566"
    budgets              = "http://localhost:4566"
    costexplorer         = "http://localhost:4566"
    elb                  = "http://localhost:4566"
    elbv2                = "http://localhost:4566"
    ecr                  = "http://localhost:4566"
    ecs                  = "http://localhost:4566"
    ecrpublic            = "http://localhost:4566"
    lambda               = "http://localhost:4566"
  }
}