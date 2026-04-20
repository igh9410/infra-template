output "github_oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.github.arn
  description = "ARN of the GitHub Actions OIDC provider in the prod account."
}

output "github_role_arn" {
  value       = aws_iam_role.github.arn
  description = "ARN of the GitHub Actions IAM role in the prod account."
}

output "github_role_name" {
  value       = aws_iam_role.github.name
  description = "Name of the GitHub Actions IAM role in the prod account."
}
