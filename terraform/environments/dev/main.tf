locals {
  modules_path = "../prod/modules"
}

module "settings" {
  source = "${local.modules_path}/settings"
}

module "network" {
  source = "${local.modules_path}/network"
  vpc_settings = {
    name       = "Kubernetes"
    region     = module.settings.aws_regions.north_virginia
    cidr_block = "10.0.0.0/16"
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

  cluster_name = "idp-platform-eks"
  vpc_id       = module.network.vpc_id
  # Free-tier / no-NAT: run nodes in public subnets
  subnet_ids = module.network.public_subnets_id
}
# Can't make Floci works with budget
#module "finops" {
#  source = "${local.modules_path}/finops"
#
#  monthly_limit_usd = 50
#  alert_email       = "m-y.laveder@protonmail.com" # set your email to receive alerts
#  project_tag       = "IDP_Platform"
#}

# ArgoCD is deployed against a real EKS cluster; dev uses Floci which does not
# provide a working Kubernetes API, so this module is disabled in dev.
# module "argocd" {
#   source = "${local.modules_path}/argocd"
#
#   cluster_name = module.eks.cluster_name
#   depends_on   = [module.eks]
# }