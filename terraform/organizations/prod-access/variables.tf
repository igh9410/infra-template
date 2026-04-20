variable "region" {
  type        = string
  default     = "ap-northeast-2"
  description = "AWS region used by this bootstrap stack."
}

variable "management_profile" {
  type        = string
  default     = "my-project-org"
  description = "AWS CLI profile for the management account."
}

variable "dev_profile" {
  type        = string
  default     = "my-project"
  description = "AWS CLI profile for the existing dev account."
}

variable "prod_profile_name" {
  type        = string
  default     = "my-project-prod"
  description = "AWS CLI profile name to use for the production account."
}

variable "prod_account_id" {
  type        = string
  description = "Production AWS account ID created by the bootstrap stack."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.prod_account_id))
    error_message = "prod_account_id must be a 12-digit AWS account ID."
  }
}

variable "bootstrap_role_name" {
  type        = string
  default     = "OrganizationAccountAccessRole"
  description = "Role name in prod account that management account can assume."
}

variable "prod_access_role_name" {
  type        = string
  default     = "MyProjectProdAccessFromDev"
  description = "Role created in prod and trusted by dev account principals."
}

variable "dev_trusted_role_arns" {
  type        = list(string)
  default     = []
  description = "Optional explicit IAM role/user ARNs in dev that may assume the prod access role. If empty, trust dev account root."
}

variable "prod_access_policy_arns" {
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  description = "Managed policy ARNs attached to the prod access role."
}

variable "max_session_duration" {
  type        = number
  default     = 3600
  description = "Max session duration in seconds for the prod access role."

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "max_session_duration must be between 3600 and 43200."
  }
}
