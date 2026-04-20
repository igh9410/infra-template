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

provider "aws" {
  alias   = "prod"
  profile = var.management_profile
  region  = var.region

  assume_role {
    role_arn     = "arn:aws:iam::${var.prod_account_id}:role/${var.bootstrap_role_name}"
    session_name = "organizations-prod-bootstrap"
  }
}

data "aws_caller_identity" "dev" {
  provider = aws.dev
}

locals {
  default_tags = {
    Application = "organizations-prod-access"
    ManagedBy   = "terraform"
  }

  trusted_principals = length(var.dev_trusted_role_arns) > 0 ? var.dev_trusted_role_arns : [
    "arn:aws:iam::${data.aws_caller_identity.dev.account_id}:root"
  ]
}

data "aws_iam_policy_document" "prod_assume_role" {
  statement {
    sid     = "AllowDevAccountAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = local.trusted_principals
    }
  }
}

resource "aws_iam_role" "dev_access" {
  provider = aws.prod

  name                 = var.prod_access_role_name
  description          = "Prod access role assumable by dev account IAM principals."
  max_session_duration = var.max_session_duration
  assume_role_policy   = data.aws_iam_policy_document.prod_assume_role.json
}

resource "aws_iam_role_policy_attachment" "dev_access" {
  provider = aws.prod
  for_each = toset(var.prod_access_policy_arns)

  role       = aws_iam_role.dev_access.name
  policy_arn = each.value
}
