
data "terraform_remote_state" "advertisement_redirect_lambda" {
  backend = "s3"
  config = {
    bucket  = "my-project-terraform"
    key     = "my-project-lambdas/dev/terraform.tfstate"
    region  = "ap-northeast-2"
  }
}

data "terraform_remote_state" "my-project_web_frontend_dev" {
  backend = "s3"
  config = {
    bucket  = "my-project-terraform"
    key     = "my-project-web-frontend/dev/terraform.tfstate"
    region  = "ap-northeast-2"
  }
}
