provider "aws" {
  region = var.region
}

locals {
  public_subnets = [
    { cidr = "10.0.0.0/24", az = "ap-northeast-2a", name = "my-project-vpc-public-subnet-a" },
    { cidr = "10.0.1.0/24", az = "ap-northeast-2b", name = "my-project-vpc-public-subnet-b" },
    { cidr = "10.0.2.0/24", az = "ap-northeast-2c", name = "my-project-vpc-public-subnet-c" }
  ]
  private_subnets = [
    { cidr = "10.1.0.0/22", az = "ap-northeast-2a", enable_nat = true, name = "my-project-vpc-eks-subnet-a" },
    { cidr = "10.1.4.0/22", az = "ap-northeast-2b", enable_nat = true, name = "my-project-vpc-eks-subnet-b" },
    { cidr = "10.1.8.0/22", az = "ap-northeast-2c", enable_nat = true, name = "my-project-vpc-eks-subnet-c" }
  ]

  vpc_secondary_cidr_blocks = [
    "10.1.0.0/16"
  ]
}
module "vpc" {
  source = "../modules/vpc"

  name                  = "my-project"
  vpc_cidr              = var.vpc_cidr
  secondary_cidr_blocks = local.vpc_secondary_cidr_blocks
  azs                   = ["ap-northeast-2a", "ap-northeast-2b", "ap-northeast-2c"]
  public_subnets        = local.public_subnets
  private_subnets       = local.private_subnets

  nat_gateway_manual_addresses = var.nat_gateway_manual_addresses

  tags = {
    Project = "my-project"
  }
}

