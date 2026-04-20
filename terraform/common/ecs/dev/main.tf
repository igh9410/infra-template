provider "aws" {
  region  = "ap-northeast-2"
}

module "ecs_cluster" {
  source  = "terraform-aws-modules/ecs/aws//modules/cluster"
  version = "6.10.0"
  name    = "dev"

  default_capacity_provider_strategy = {
    FARGATE = {
      weight = 50
    }
    FARGATE_SPOT = {
      weight = 50
      base   = 20
    }
  }

  setting = [
    { name = "containerInsights", value = "enabled" }
  ]

  tags = {
    Environment = "dev"
  }
}
