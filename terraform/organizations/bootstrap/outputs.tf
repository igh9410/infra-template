output "organization_id" {
  value       = aws_organizations_organization.this.id
  description = "Organizations ID (o-xxxxxx)."
}

output "management_account_id" {
  value       = data.aws_caller_identity.management.account_id
  description = "Management account ID."
}

output "dev_account_id" {
  value       = data.aws_caller_identity.dev.account_id
  description = "Current dev account ID (profile my-project)."
}

output "prod_account_id" {
  value       = aws_organizations_account.prod.id
  description = "Created production account ID."
}

output "prod_bootstrap_role_arn" {
  value       = "arn:aws:iam::${aws_organizations_account.prod.id}:role/${var.bootstrap_role_name}"
  description = "Initial AWS Organizations access role in the prod account."
}

output "dev_invite_command" {
  value       = "aws organizations invite-account-to-organization --target Id=${data.aws_caller_identity.dev.account_id},Type=ACCOUNT --profile ${var.management_profile}"
  description = "Run in management account to invite the existing dev account."
}

output "dev_accept_invite_hint" {
  value       = "aws organizations list-handshakes-for-account --filter ActionType=INVITE --profile ${var.dev_profile}"
  description = "Run in dev account, get handshake ID, then accept it with aws organizations accept-handshake."
}

output "dev_accept_invite_command_template" {
  value       = "aws organizations accept-handshake --handshake-id <HANDSHAKE_ID> --profile ${var.dev_profile}"
  description = "Command template to accept the dev invitation."
}
