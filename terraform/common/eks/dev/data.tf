data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = "my-project-terraform"
    key    = "my-project/network/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

data "aws_subnets" "eks_subnets" {
  filter {
    name   = "tag:Name"
    values = ["my-project-vpc-eks-subnet-*"]
  }
}

data "aws_subnets" "public_subnets" {
  filter {
    name   = "tag:Name"
    values = ["my-project-vpc-public-subnet-*"]
  }
}