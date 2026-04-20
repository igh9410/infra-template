variable "prod_account_id" {
  type        = string
  default     = "000000000000"
  description = "Production AWS account ID assumed by this stack."
}

variable "prod_access_role_name" {
  type        = string
  default     = "MyProjectProdAccessFromDev"
  description = "Role name in the production account assumed from the dev account."
}

variable "github_role_name" {
  type        = string
  default     = "GitHub"
  description = "IAM role name used by GitHub Actions in the prod account."
}

variable "github_sub_patterns" {
  type        = list(string)
  default     = ["repo:my-project/*"]
  description = "GitHub OIDC subject patterns allowed to assume the role."
}

variable "github_oidc_url" {
  type        = string
  default     = "https://token.actions.githubusercontent.com"
  description = "GitHub Actions OIDC issuer URL."
}

variable "github_oidc_client_ids" {
  type        = list(string)
  default     = ["sts.amazonaws.com"]
  description = "OIDC audiences allowed for GitHub Actions role assumption."
}

variable "github_oidc_thumbprints" {
  type        = list(string)
  default     = ["2b18947a6a9fc7764fd8b5fb18a863b0c6dac24f"]
  description = "Thumbprints for the GitHub Actions OIDC provider certificate chain."
}

variable "github_role_policy_arns" {
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/PowerUserAccess"]
  description = "Managed policies attached to the GitHub role."
}

variable "max_session_duration" {
  type        = number
  default     = 3600
  description = "Max session duration in seconds for the GitHub role."

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "max_session_duration must be between 3600 and 43200."
  }
}
