provider "aws" {
  region = "ap-northeast-2"

  assume_role {
    role_arn     = "arn:aws:iam::${var.prod_account_id}:role/${var.prod_access_role_name}"
    session_name = "terraform-common-network-prod"
  }
}
