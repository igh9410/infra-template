terraform {
  backend "s3" {
    bucket       = "my-project-terraform"
    key          = "organizations/bootstrap/terraform.state"
    profile      = "my-project"
    region       = "ap-northeast-2"
    use_lockfile = true
    encrypt      = true
  }
}
