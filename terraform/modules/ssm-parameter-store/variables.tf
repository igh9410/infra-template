variable "environment_name" {
  type        = string
  description = "Environment segment used in SSM parameter names (for example: dev, qa, prod)."

  validation {
    condition     = trimspace(var.environment_name) != ""
    error_message = "environment_name must not be empty."
  }
}

variable "application_name" {
  type        = string
  description = "Application segment used in SSM parameter names."

  validation {
    condition     = trimspace(var.application_name) != ""
    error_message = "application_name must not be empty."
  }
}

variable "parameters" {
  type = map(object({
    value       = string
    sensitive   = optional(bool, false)
    description = optional(string)
  }))
  default     = {}
  description = "Map of environment variable names to values and metadata."
}

variable "kms_key_id" {
  type        = string
  default     = null
  description = "Optional KMS key ID/ARN used for SecureString parameters. Defaults to AWS managed key when null."

  validation {
    condition     = var.kms_key_id == null || trimspace(var.kms_key_id) != ""
    error_message = "kms_key_id must be null or a non-empty string."
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Additional tags merged with default Application and Environment tags."
}
