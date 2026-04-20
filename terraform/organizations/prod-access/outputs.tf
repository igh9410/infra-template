output "prod_access_role_arn" {
  value       = aws_iam_role.dev_access.arn
  description = "Role ARN to assume from dev account for production access."
}

output "prod_profile_config_snippet" {
  value       = <<-EOT
    [profile ${var.prod_profile_name}]
    role_arn = ${aws_iam_role.dev_access.arn}
    source_profile = ${var.dev_profile}
    region = ${var.region}
  EOT
  description = "AWS config profile snippet for production access."
}

output "assume_role_test_command" {
  value       = "aws sts get-caller-identity --profile ${var.prod_profile_name}"
  description = "Command to validate the my-project-prod profile after configuration."
}
