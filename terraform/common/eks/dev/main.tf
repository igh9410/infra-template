provider "aws" {
  region = "ap-northeast-2"
}

provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    # This requires the awscli to be installed locally where Terraform is executed
    args = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
  }
}

provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
    }
  }
}

locals {
  name = "my-project-eks"
}

module "eks" {
  source = "../../modules/eks"

  name                = "my-project-eks"
  vpc_id              = data.terraform_remote_state.vpc.outputs.vpc_id
  private_subnet_ids  = data.aws_subnets.eks_subnets.ids
  eks_version         = "1.34"
  authentication_mode = "API_AND_CONFIG_MAP"
  admin_users         = ["<replace-me>"]

  additional_node_sg_inbound = {
    alb = {
      description                  = "Allow traffic from ALB"
      referenced_security_group_id = aws_security_group.alb_sg.id
    }
  }

  addons = {
    vpc-cni = {
      addon_version = "v1.20.4-eksbuild.1"
    }
    coredns = {
      addon_version = "v1.12.4-eksbuild.1"
      configuration_values = jsonencode({
        computeType = "fargate"

        replicaCount = 2
        resources = {
          limits   = { cpu = "250m", memory = "512Mi" }
          requests = { cpu = "250m", memory = "512Mi" }
        }
      })
    }
    kube-proxy = {
      addon_version = "v1.34.0-eksbuild.2" # 현 기준 ap-northeast-2 리전에서 최신 버전은 v1.34.0-eksbuild.2
    }
  }

  node_groups = {
    my-project-eks-node-group = {
      desired_size    = 2
      min_size        = 2
      max_size        = 4
      instance_types  = ["t4g.small", "t4g.medium"]
      ami_type        = "BOTTLEROCKET_ARM_64" # Bottlerocket AMI 사용. Bottlerocket는 노드 관리 및 업데이트를 자동화하고 보안을 강화하는 컨테이너 기반 OS. Immutable한 OS이므로 보안을 강화하고 안정성을 높임.
      capacity_type   = "ON_DEMAND"
      max_unavailable = 1
    }
  }
}