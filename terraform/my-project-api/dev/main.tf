provider "aws" {
  region  = "ap-northeast-2"
  default_tags {
    tags = local.tags
  }
}

locals {
  env         = "dev"
  application = "my-project-api"

  tags = {
    Environment = "dev"
    Application = "my-project-api"
  }
}
