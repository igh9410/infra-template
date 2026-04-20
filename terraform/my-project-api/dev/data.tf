data "aws_vpc" "vpc" {
  filter {
    name   = "tag:Name"
    values = ["dev-vpc"]
  }
}



data "aws_ecs_cluster" "ecs_cluster" {
  cluster_name = local.env
}

data "aws_ecr_image" "service_image" {
  repository_name = local.application
  most_recent     = true
}

data "aws_lb_target_group" "alb_tg" {
  name = "${local.env}-${local.application}"
}

data "aws_route53_zone" "zone" {
  name = "my-project.com"
}