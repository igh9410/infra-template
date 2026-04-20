provider "aws" {
  region = "ap-northeast-2"

  assume_role {
    role_arn     = "arn:aws:iam::${var.prod_account_id}:role/${var.prod_access_role_name}"
    session_name = "terraform-common-ecs-prod"
  }
}

module "ecs_cluster" {
  source  = "terraform-aws-modules/ecs/aws//modules/cluster"
  version = "6.10.0"
  name    = "prod"

  default_capacity_provider_strategy = {
    FARGATE = {
      weight = 50
      base   = 20
    }
    FARGATE_SPOT = {
      weight = 50
    }
  }

  setting = [
    { name = "containerInsights", value = "enabled" }
  ]

  tags = {
    Environment = "prod"
  }
}
