provider "aws" {
  region = "ap-northeast-2"

  assume_role {
    role_arn     = "arn:aws:iam::${var.prod_account_id}:role/${var.prod_access_role_name}"
    session_name = "terraform-common-acm-prod"
  }

  default_tags {
    tags = local.tags
  }
}

provider "aws" {
  alias  = "dns"
  region = "ap-northeast-2"
}

provider "aws" {
  alias  = "use1"
  region = "us-east-1"

  assume_role {
    role_arn     = "arn:aws:iam::${var.prod_account_id}:role/${var.prod_access_role_name}"
    session_name = "terraform-common-acm-prod-use1"
  }

  default_tags {
    tags = local.tags
  }
}

locals {
  tags = {
    Environment = "prod"
    Component   = "acm"
  }

  apex_domain     = var.base_domain
  wildcard_domain = "*.${var.base_domain}"
}

resource "aws_acm_certificate" "wildcard" {
  domain_name               = var.base_domain
  subject_alternative_names = ["*.${var.base_domain}"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate" "wildcard_cloudfront" {
  provider                  = aws.use1
  domain_name               = var.base_domain
  subject_alternative_names = ["*.${var.base_domain}"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

locals {
  regional_validation_by_domain = {
    for dvo in aws_acm_certificate.wildcard.domain_validation_options :
    dvo.domain_name => {
      name  = dvo.resource_record_name
      type  = dvo.resource_record_type
      value = dvo.resource_record_value
    }
  }

  cloudfront_validation_by_domain = {
    for dvo in aws_acm_certificate.wildcard_cloudfront.domain_validation_options :
    dvo.domain_name => {
      name  = dvo.resource_record_name
      type  = dvo.resource_record_type
      value = dvo.resource_record_value
    }
  }

  domain_validation_options = {
    regional_apex       = local.regional_validation_by_domain[local.apex_domain]
    regional_wildcard   = local.regional_validation_by_domain[local.wildcard_domain]
    cloudfront_apex     = local.cloudfront_validation_by_domain[local.apex_domain]
    cloudfront_wildcard = local.cloudfront_validation_by_domain[local.wildcard_domain]
  }
}

resource "aws_route53_record" "certificate_validation" {
  provider = aws.dns
  for_each = local.domain_validation_options

  zone_id         = var.route53_zone_id
  name            = each.value.name
  type            = each.value.type
  ttl             = 60
  records         = [each.value.value]
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "wildcard" {
  certificate_arn = aws_acm_certificate.wildcard.arn
  validation_record_fqdns = [
    aws_route53_record.certificate_validation["regional_apex"].fqdn,
    aws_route53_record.certificate_validation["regional_wildcard"].fqdn,
  ]
}

resource "aws_acm_certificate_validation" "wildcard_cloudfront" {
  provider        = aws.use1
  certificate_arn = aws_acm_certificate.wildcard_cloudfront.arn
  validation_record_fqdns = [
    aws_route53_record.certificate_validation["cloudfront_apex"].fqdn,
    aws_route53_record.certificate_validation["cloudfront_wildcard"].fqdn,
  ]
}
