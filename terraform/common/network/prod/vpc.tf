locals {
  region = "ap-northeast-2"
  azs    = ["ap-northeast-2a", "ap-northeast-2b", "ap-northeast-2c"]
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.5.1"

  name   = "prod-vpc"
  cidr   = "10.3.0.0/16"
  region = local.region

  azs                 = local.azs
  private_subnets     = ["10.3.1.0/24", "10.3.2.0/24", "10.3.3.0/24"]
  public_subnets      = ["10.3.101.0/24", "10.3.102.0/24", "10.3.103.0/24"]
  database_subnets    = ["10.3.11.0/24", "10.3.12.0/24", "10.3.13.0/24"]
  elasticache_subnets = ["10.3.14.0/24", "10.3.15.0/24", "10.3.16.0/24"]

  enable_nat_gateway = false
  enable_vpn_gateway = false

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Environment = "prod"
  }
}
