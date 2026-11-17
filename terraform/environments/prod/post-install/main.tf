locals {
  aws_region             = "ap-southeast-2"
  cluster_name           = data.terraform_remote_state.infra_state.outputs.cluster_name
  cluster_endpoint       = data.terraform_remote_state.infra_state.outputs.cluster_endpoint
  cluster_ca_certificate = data.terraform_remote_state.infra_state.outputs.cluster_ca_certificate
  #TODO reference ?
  terraform_role_arn = "arn:aws:iam::646468991444:role/IDP_Platform-TerraformNetworkRole"

  infra_state_bucket = "idp-platform-project-remote-tf-state"
  infra_state_key    = "prod/terraform.tfstate"
}

data "terraform_remote_state" "infra_state" {
  backend = "s3"

  config = {
    bucket = local.infra_state_bucket
    key    = local.infra_state_key
    region = local.aws_region
  }
}

provider "aws" {
  region = local.aws_region

  assume_role {
    role_arn = local.terraform_role_arn
  }
}

provider "helm" {
  kubernetes = {
    host                   = local.cluster_endpoint
    cluster_ca_certificate = base64decode(local.cluster_ca_certificate)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = [
        "eks", "get-token",
        "--cluster-name", local.cluster_name,
        "--region", local.aws_region,
        "--role-arn", local.terraform_role_arn,
      ]
    }
  }
}

module "argocd" {
  source = "../modules/argocd"

  allowed_source_cidrs = var.argocd_allowed_source_cidrs
}
