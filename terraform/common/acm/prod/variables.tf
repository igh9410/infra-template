variable "base_domain" {
  type        = string
  default     = "my-project.com"
  description = "Base domain to include in certificate SANs."
}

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

variable "route53_zone_id" {
  type        = string
  default     = "Z090720851XP4ZUBD9N9"
  description = "Public Route53 hosted zone ID in the dev account for DNS validation records."
}
