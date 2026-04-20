variable "name" {
  type        = string
  description = "Name prefix used for CloudFront and related resources."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Whether the CloudFront distribution is enabled."
}

variable "comment" {
  type        = string
  default     = null
  description = "Optional comment for the CloudFront distribution."
}

variable "aliases" {
  type        = list(string)
  default     = []
  description = "Alternate domain names (CNAMEs) for the CloudFront distribution."
}

variable "s3_bucket_name" {
  type        = string
  description = "S3 bucket name that stores static website files."
}

variable "s3_force_destroy" {
  type        = bool
  default     = false
  description = "If true, delete all objects so the bucket can be destroyed."
}

variable "s3_object_ownership" {
  type        = string
  default     = "BucketOwnerEnforced"
  description = "S3 object ownership setting."

  validation {
    condition     = contains(["BucketOwnerPreferred", "ObjectWriter", "BucketOwnerEnforced"], var.s3_object_ownership)
    error_message = "s3_object_ownership must be one of: BucketOwnerPreferred, ObjectWriter, BucketOwnerEnforced."
  }
}

variable "s3_versioning_enabled" {
  type        = bool
  default     = false
  description = "Enable versioning for the website bucket."
}

variable "s3_enable_default_encryption" {
  type        = bool
  default     = true
  description = "Enable SSE-S3 default encryption on the website bucket."
}

variable "use_cloudfront_default_certificate" {
  type        = bool
  default     = false
  description = "Use CloudFront default certificate instead of ACM certificate."
}

variable "acm_certificate_arn" {
  type        = string
  default     = null
  description = "ACM certificate ARN in us-east-1 for CloudFront."

  validation {
    condition = var.use_cloudfront_default_certificate || (
      var.acm_certificate_arn != null &&
      trimspace(var.acm_certificate_arn) != ""
    )
    error_message = "acm_certificate_arn must be set when use_cloudfront_default_certificate is false."
  }
}

variable "ssl_support_method" {
  type        = string
  default     = "sni-only"
  description = "How CloudFront serves HTTPS requests (sni-only, vip, static-ip)."

  validation {
    condition     = contains(["sni-only", "vip", "static-ip"], var.ssl_support_method)
    error_message = "ssl_support_method must be one of: sni-only, vip, static-ip."
  }
}

variable "minimum_protocol_version" {
  type        = string
  default     = "TLSv1.2_2021"
  description = "Minimum TLS protocol version for viewer HTTPS."
}

variable "price_class" {
  type        = string
  default     = "PriceClass_200"
  description = "CloudFront price class."

  validation {
    condition     = contains(["PriceClass_All", "PriceClass_200", "PriceClass_100"], var.price_class)
    error_message = "price_class must be one of: PriceClass_All, PriceClass_200, PriceClass_100."
  }
}

variable "is_ipv6_enabled" {
  type        = bool
  default     = true
  description = "Enable IPv6 for the CloudFront distribution."
}

variable "http_version" {
  type        = string
  default     = "http2and3"
  description = "Maximum HTTP version supported by the distribution."

  validation {
    condition     = contains(["http1.1", "http2", "http2and3", "http3"], var.http_version)
    error_message = "http_version must be one of: http1.1, http2, http2and3, http3."
  }
}

variable "default_root_object" {
  type        = string
  default     = "index.html"
  description = "Default object returned when a request points to the root."
}

variable "default_viewer_protocol_policy" {
  type        = string
  default     = "redirect-to-https"
  description = "Viewer protocol policy for the default cache behavior."

  validation {
    condition     = contains(["allow-all", "https-only", "redirect-to-https"], var.default_viewer_protocol_policy)
    error_message = "default_viewer_protocol_policy must be one of: allow-all, https-only, redirect-to-https."
  }
}

variable "default_allowed_methods" {
  type        = list(string)
  default     = ["GET", "HEAD", "OPTIONS"]
  description = "Allowed HTTP methods for the default cache behavior."
}

variable "default_cached_methods" {
  type        = list(string)
  default     = ["GET", "HEAD"]
  description = "HTTP methods cached by the default cache behavior."
}

variable "default_compress" {
  type        = bool
  default     = true
  description = "Enable automatic compression for default cache behavior."
}

variable "default_cache_policy_id" {
  type        = string
  default     = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  description = "Cache policy ID for default cache behavior (default: Managed-CachingOptimized)."
}

variable "default_origin_request_policy_id" {
  type        = string
  default     = null
  description = "Origin request policy ID for default cache behavior."
}

variable "default_response_headers_policy_id" {
  type        = string
  default     = null
  description = "Response headers policy ID for default cache behavior."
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
  description = "Path-based cache behaviors to apply before default behavior."
}

variable "spa_mode" {
  type        = bool
  default     = true
  description = "When true, map 403/404 to the SPA index page."
}

variable "spa_index_document" {
  type        = string
  default     = "/index.html"
  description = "SPA index path used in custom error response."
}

variable "geo_restriction_type" {
  type        = string
  default     = "none"
  description = "Geo restriction type (none, whitelist, blacklist)."

  validation {
    condition     = contains(["none", "whitelist", "blacklist"], var.geo_restriction_type)
    error_message = "geo_restriction_type must be one of: none, whitelist, blacklist."
  }

  validation {
    condition     = var.geo_restriction_type == "none" || length(var.geo_restriction_locations) > 0
    error_message = "geo_restriction_locations must be set when geo_restriction_type is whitelist or blacklist."
  }
}

variable "geo_restriction_locations" {
  type        = list(string)
  default     = []
  description = "List of country codes for geo restriction."
}

variable "wait_for_deployment" {
  type        = bool
  default     = false
  description = "Wait for distribution deployment completion during apply."
}

variable "attach_bucket_policy" {
  type        = bool
  default     = true
  description = "Attach S3 bucket policy that allows CloudFront OAC reads."
}

variable "create_route53_alias_records" {
  type        = bool
  default     = false
  description = "Create Route53 alias A/AAAA records for aliases."
}

variable "route53_record_names" {
  type        = list(string)
  default     = null
  description = "DNS record names to create when create_route53_alias_records is true. Defaults to aliases."
}

variable "route53_zone_id" {
  type        = string
  default     = null
  description = "Hosted zone ID used when create_route53_alias_records is true."

  validation {
    condition = !var.create_route53_alias_records || (
      var.route53_zone_id != null &&
      trimspace(var.route53_zone_id) != ""
    )
    error_message = "route53_zone_id must be set when create_route53_alias_records is true."
  }
}

variable "route53_allow_overwrite" {
  type        = bool
  default     = true
  description = "Allow Route53 alias records to overwrite existing records."
}

variable "redirect_root_to_www" {
  type        = bool
  default     = false
  description = "If true, requests for root_domain are redirected to www_domain."

  validation {
    condition = !var.redirect_root_to_www || (
      var.root_domain != null &&
      var.www_domain != null &&
      trimspace(var.root_domain) != "" &&
      trimspace(var.www_domain) != "" &&
      contains(var.aliases, var.root_domain) &&
      contains(var.aliases, var.www_domain)
    )
    error_message = "When redirect_root_to_www is true, set root_domain/www_domain and include both in aliases."
  }
}

variable "root_domain" {
  type        = string
  default     = null
  description = "Apex/root domain (for example my-project.com)."
}

variable "www_domain" {
  type        = string
  default     = null
  description = "WWW domain (for example www.my-project.com)."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Resource tags."
}
