provider "aws" {
  profile = var.management_profile
  region  = var.region

  default_tags {
    tags = local.default_tags
  }
}

provider "aws" {
  alias   = "dev"
  profile = var.dev_profile
  region  = var.region
}

data "aws_caller_identity" "management" {}

data "aws_caller_identity" "dev" {
  provider = aws.dev
}

locals {
  default_tags = {
    Application = "organizations-bootstrap"
    ManagedBy   = "terraform"
  }
}

resource "aws_organizations_organization" "this" {
  feature_set                   = "ALL"
  aws_service_access_principals = var.aws_service_access_principals
  enabled_policy_types          = var.enabled_policy_types
}

resource "aws_organizations_organizational_unit" "dev" {
  name      = var.dev_ou_name
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "prod" {
  name      = var.prod_ou_name
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_account" "prod" {
  name      = var.prod_account_name
  email     = var.prod_account_email
  parent_id = aws_organizations_organizational_unit.prod.id

  role_name                  = var.bootstrap_role_name
  iam_user_access_to_billing = var.prod_iam_user_access_to_billing ? "ALLOW" : "DENY"
  close_on_deletion          = false

  lifecycle {
    prevent_destroy = true
  }
}
