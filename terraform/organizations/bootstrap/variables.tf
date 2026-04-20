variable "region" {
  type        = string
  default     = "ap-northeast-2"
  description = "AWS region used by this bootstrap stack."
}

variable "management_profile" {
  type        = string
  default     = "my-project-org"
  description = "AWS CLI profile for the management (organization root) account."
}

variable "dev_profile" {
  type        = string
  default     = "my-project"
  description = "AWS CLI profile for the existing dev account."
}

variable "dev_ou_name" {
  type        = string
  default     = "dev"
  description = "Name of the development OU."
}

variable "prod_ou_name" {
  type        = string
  default     = "prod"
  description = "Name of the production OU."
}

variable "prod_account_name" {
  type        = string
  default     = "my-project-prod"
  description = "Display name of the new production account."
}

variable "prod_account_email" {
  type        = string
  description = "Unique email for the new AWS production account."

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.prod_account_email))
    error_message = "prod_account_email must be a valid email address."
  }
}

variable "bootstrap_role_name" {
  type        = string
  default     = "OrganizationAccountAccessRole"
  description = "Initial role name created in new member accounts by AWS Organizations."
}

variable "prod_iam_user_access_to_billing" {
  type        = bool
  default     = true
  description = "Whether IAM users/roles can access billing in the prod account."
}

variable "enabled_policy_types" {
  type        = list(string)
  default     = ["SERVICE_CONTROL_POLICY"]
  description = "Organization policy types to enable."
}

variable "aws_service_access_principals" {
  type        = list(string)
  default     = []
  description = "Optional AWS service principals to enable trusted access for."
}
