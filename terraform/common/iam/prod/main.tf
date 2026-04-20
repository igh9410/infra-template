provider "aws" {
  region = "ap-northeast-2"

  assume_role {
    role_arn     = "arn:aws:iam::${var.prod_account_id}:role/${var.prod_access_role_name}"
    session_name = "terraform-common-iam-prod"
  }

  default_tags {
    tags = local.tags
  }
}

locals {
  tags = {
    Environment = "prod"
    Component   = "iam"
  }
}

data "aws_iam_policy_document" "github_assume_role" {
  statement {
    sid    = "GitHubActionsAssumeRole"
    effect = "Allow"

    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = var.github_oidc_client_ids
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = var.github_sub_patterns
    }
  }
}

data "aws_iam_policy_document" "pass_role_all" {
  statement {
    sid    = "PassRoleAll"
    effect = "Allow"

    actions   = ["iam:PassRole"]
    resources = ["*"]
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  url = var.github_oidc_url

  client_id_list  = var.github_oidc_client_ids
  thumbprint_list = var.github_oidc_thumbprints

  tags = local.tags
}

resource "aws_iam_role" "github" {
  name                 = var.github_role_name
  description          = "GitHub CICD"
  max_session_duration = var.max_session_duration
  assume_role_policy   = data.aws_iam_policy_document.github_assume_role.json

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "github" {
  for_each = toset(var.github_role_policy_arns)

  role       = aws_iam_role.github.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "pass_role_all" {
  name   = "PassRoleAll"
  role   = aws_iam_role.github.id
  policy = data.aws_iam_policy_document.pass_role_all.json
}
