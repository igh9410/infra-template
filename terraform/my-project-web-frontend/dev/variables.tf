variable "base_domain" {
  type        = string
  default     = "my-project.com"
  description = "Base domain used for frontend aliases."
}

variable "website_bucket_name" {
  type        = string
  default     = null
  description = "Optional override for S3 bucket name. Defaults to {env}-{application}."
}

variable "acm_certificate_arn" {
  type        = string
  description = "ACM certificate ARN in us-east-1 for CloudFront."
}

variable "ssl_support_method" {
  type        = string
  default     = "sni-only"
  description = "How CloudFront serves HTTPS requests."
}

variable "minimum_protocol_version" {
  type        = string
  default     = "TLSv1.2_2021"
  description = "Minimum TLS protocol version for CloudFront."
}

variable "price_class" {
  type        = string
  default     = "PriceClass_200"
  description = "CloudFront price class."
}

variable "ordered_cache_behaviors" {
  type = list(object({
    path_pattern               = string
    cache_policy_id            = string
    viewer_protocol_policy     = optional(string, "redirect-to-https")
    allowed_methods            = optional(list(string), ["GET", "HEAD", "OPTIONS"])
    cached_methods             = optional(list(string), ["GET", "HEAD"])
    origin_request_policy_id   = optional(string)
    response_headers_policy_id = optional(string)
    compress                   = optional(bool, true)
  }))
  default     = []
  description = "Additional path-based cache behaviors."
}

variable "ssm_parameters" {
  type = map(object({
    value       = string
    sensitive   = optional(bool, false)
    description = optional(string)
  }))
  default = {
    BACKEND_API_URL = {
      value       = "https://dev-api.my-project.com"
      sensitive   = false
      description = "Backend API URL consumed by the frontend."
    }
  }
  description = "Frontend environment variables to store in SSM Parameter Store."
}

variable "ssm_kms_key_id" {
  type        = string
  default     = null
  description = "Optional KMS key ID/ARN used for secure SSM parameters."

  validation {
    condition     = var.ssm_kms_key_id == null || trimspace(var.ssm_kms_key_id) != ""
    error_message = "ssm_kms_key_id must be null or a non-empty string."
  }
}
