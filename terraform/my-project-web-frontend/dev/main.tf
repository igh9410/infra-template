provider "aws" {
  region  = "ap-northeast-2"
  default_tags {
    tags = local.tags
  }
}


provider "aws" {
  alias   = "useast"
  region  = "us-east-1"
  default_tags {
    tags = local.tags
  }
}

locals {
  env           = "dev"
  application   = "my-project-web-frontend"
  resource_name = "${local.env}-${local.application}"
  base_domain   = var.base_domain

  subdomain = local.env == "prod" ? "www" : local.env

  cloudfront_aliases = local.env == "prod" ? [
    "www.${local.base_domain}",
    local.base_domain
    ] : [
    "${local.subdomain}.${local.base_domain}",
    local.base_domain
  ]

  route53_alias_records = local.env == "prod" ? [
    "www.${local.base_domain}",
    local.base_domain
    ] : [
    "${local.subdomain}.${local.base_domain}"
  ]

  website_bucket_name = coalesce(var.website_bucket_name, local.resource_name)

  acm_certificate_arn          = "arn:aws:acm:us-east-1:000000000000:certificate/<replace-me>"
  create_route53_alias_records = true
  route53_zone_id              = "Z090720851XP4ZUBD9N9"

  tags = {
    Environment = "dev"
    Application = "my-project-web-frontend"
  }
}

module "website_cdn" {
  source = "../../modules/cloudfront-s3-website"

  name           = local.resource_name
  aliases        = local.cloudfront_aliases
  s3_bucket_name = local.website_bucket_name

  acm_certificate_arn      = var.acm_certificate_arn
  ssl_support_method       = var.ssl_support_method
  minimum_protocol_version = var.minimum_protocol_version

  price_class             = var.price_class
  ordered_cache_behaviors = var.ordered_cache_behaviors
  wait_for_deployment     = true

  redirect_root_to_www = local.env == "prod"
  root_domain          = local.base_domain
  www_domain           = "www.${local.base_domain}"

  create_route53_alias_records = local.create_route53_alias_records
  route53_zone_id              = local.route53_zone_id
  route53_record_names         = local.route53_alias_records

  tags = local.tags
}

module "frontend_ssm_parameters" {
  source = "../../modules/ssm-parameter-store"

  environment_name = local.env
  application_name = local.application
  parameters       = var.ssm_parameters
  kms_key_id       = var.ssm_kms_key_id
  tags             = local.tags
}
