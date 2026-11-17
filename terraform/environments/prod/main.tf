locals {
  modules_path = "./modules"
  vpc_name     = "Kubernetes"
  cidr_block   = "10.0.0.0/16"
  cluster_name = "idp-platform-eks"

  monthly_limit_usd = 50
  alert_email       = "m-y.laveder@protonmail.com" # set your email to receive alerts
  project_tag       = "IDP_Platform"
}

module "settings" {
  source = "${local.modules_path}/settings"
}

module "network" {
  source = "${local.modules_path}/network"
  vpc_settings = {
    name       = local.vpc_name
    region     = module.settings.aws_regions.sydney
    cidr_block = local.cidr_block
  }
  subnets = {
    // public
    public1 = {
      cidr_block              = "10.0.1.0/24"
      map_public_ip_on_launch = true
    },
    public2 = {
      cidr_block              = "10.0.2.0/24"
      map_public_ip_on_launch = true
    },
    // private
    private11 = {
      cidr_block              = "10.0.11.0/24"
      map_public_ip_on_launch = false
    },
    private12 = {
      cidr_block              = "10.0.12.0/24"
      map_public_ip_on_launch = false
    }
  }
}

module "security" {
  source = "${local.modules_path}/security"

  vpc_id = module.network.vpc_id
}

module "eks" {
  source = "${local.modules_path}/eks"

  cluster_name = local.cluster_name
  vpc_id       = module.network.vpc_id
  # TODO: reference
  terraform_role_arn = "arn:aws:iam::646468991444:role/IDP_Platform-TerraformNetworkRole"
  # Free-tier / no-NAT: run nodes in public subnets
  subnet_ids = module.network.public_subnets_id
}

module "finops" {
  source = "${local.modules_path}/finops"

  monthly_limit_usd = local.monthly_limit_usd
  alert_email       = local.alert_email
  project_tag       = local.project_tag
}
