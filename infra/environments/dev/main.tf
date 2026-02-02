locals {
  platform = {
    aws_region = "us-east-1"

    cluster_name    = "adi-eks-dev"
    cluster_version = "1.30"

    vpc_cidr = "10.0.0.0/16"
    public_subnet_cidrs = [
      "10.0.0.0/20",
      "10.0.16.0/20",
      "10.0.32.0/20",
    ]
    private_subnet_cidrs = [
      "10.0.48.0/20",
      "10.0.64.0/20",
      "10.0.80.0/20",
    ]

    tags = {
      Environment = "dev"
      Project     = "eks-platform"
    }

    node_instance_types = ["t3.medium"]
    node_min_size       = 2
    node_desired_size   = 2
    node_max_size       = 4

    ecr_repository_name    = "hello-world"
    ecr_scan_on_push       = true
    ecr_image_tag_mutability = "MUTABLE"
  }

  gitops = {
    argocd_namespace     = "argocd"
    argocd_chart_version = "6.7.17"

    gitops_repo_url      = "https://github.com/ARAADIGIT/eks-platform.git"
    gitops_repo_revision = "main"
    gitops_app_path      = "gitops/hello-world"

    hello_world_namespace = "hello-world"
  }
}

provider "aws" {
  region = local.platform.aws_region
}

module "platform" {
  source = "../../../modules/platform"

  cluster_name          = local.platform.cluster_name
  cluster_version       = local.platform.cluster_version
  vpc_cidr              = local.platform.vpc_cidr
  public_subnet_cidrs   = local.platform.public_subnet_cidrs
  private_subnet_cidrs  = local.platform.private_subnet_cidrs
  tags                  = local.platform.tags
  node_instance_types   = local.platform.node_instance_types
  node_min_size         = local.platform.node_min_size
  node_desired_size     = local.platform.node_desired_size
  node_max_size         = local.platform.node_max_size
  ecr_repository_name   = local.platform.ecr_repository_name
  ecr_scan_on_push      = local.platform.ecr_scan_on_push
  ecr_image_tag_mutability = local.platform.ecr_image_tag_mutability
}

data "aws_eks_cluster_auth" "this" {
  name = module.platform.cluster_name

  depends_on = [module.platform]
}

provider "kubernetes" {
  host                   = module.platform.cluster_endpoint
  cluster_ca_certificate = base64decode(module.platform.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.this.token
}

provider "helm" {
  kubernetes {
    host                   = module.platform.cluster_endpoint
    cluster_ca_certificate = base64decode(module.platform.cluster_certificate_authority_data)
    token                  = data.aws_eks_cluster_auth.this.token
  }
}

module "gitops" {
  source = "../../../modules/gitops"

  argocd_namespace      = local.gitops.argocd_namespace
  argocd_chart_version  = local.gitops.argocd_chart_version
  gitops_repo_url       = local.gitops.gitops_repo_url
  gitops_repo_revision  = local.gitops.gitops_repo_revision
  gitops_app_path       = local.gitops.gitops_app_path
  hello_world_namespace = local.gitops.hello_world_namespace

  depends_on = [module.platform]
}

module "alb_controller" {
  source = "../../../modules/alb-controller"

  cluster_name      = module.platform.cluster_name
  aws_region        = local.platform.aws_region
  vpc_id            = module.platform.vpc_id
  oidc_provider     = module.platform.oidc_provider
  oidc_provider_arn = module.platform.oidc_provider_arn

  depends_on = [module.platform]
}
