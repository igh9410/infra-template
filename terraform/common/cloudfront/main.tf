
provider "aws" {
  region  = "us-east-1"
}

provider "aws" {
  alias   = "apne2"
  region  = "ap-northeast-2"
}

locals {
  redirect_domain              = "redirect.my-project.com"
  lambda_url_domain            = split("/", split("://", data.terraform_remote_state.advertisement_redirect_lambda.outputs.advertisement_redirect_function_url)[1])[0]
  redirect_acm_certificate_arn = "arn:aws:acm:us-east-1:000000000000:certificate/<replace-me>"
  redirect_zone_id             = "Z090720851XP4ZUBD9N9"
}

resource "aws_cloudfront_origin_access_control" "advertisement_redirect" {
  name                              = "advertisement-redirect-lambda-url"
  description                       = "Sign requests to Lambda Function URL"
  origin_access_control_origin_type = "lambda"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}

resource "aws_cloudfront_origin_request_policy" "advertisement_redirect" {
  name = "advertisement-redirect-forward-query"

  cookies_config {
    cookie_behavior = "none"
  }

  headers_config {
    header_behavior = "whitelist"
    headers {
      items = ["User-Agent", "Referer", "X-Forwarded-For"]
    }
  }

  query_strings_config {
    query_string_behavior = "all"
  }
}

resource "aws_cloudfront_distribution" "advertisement_redirect" {
  enabled             = true
  aliases             = [local.redirect_domain]
  default_root_object = ""

  origin {
    domain_name              = local.lambda_url_domain
    origin_id                = "advertisement-redirect-lambda-url"
    origin_access_control_id = aws_cloudfront_origin_access_control.advertisement_redirect.id

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id         = "advertisement-redirect-lambda-url"
    viewer_protocol_policy   = "redirect-to-https"
    allowed_methods          = ["GET", "HEAD", "OPTIONS"]
    cached_methods           = ["GET", "HEAD"]
    compress                 = true
    cache_policy_id          = data.aws_cloudfront_cache_policy.caching_disabled.id
    origin_request_policy_id = aws_cloudfront_origin_request_policy.advertisement_redirect.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = local.redirect_acm_certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

resource "aws_route53_record" "advertisement_redirect" {
  zone_id = local.zone_id
  name    = local.redirect_domain
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.advertisement_redirect.domain_name
    zone_id                = aws_cloudfront_distribution.advertisement_redirect.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_lambda_permission" "advertisement_redirect_cloudfront_url" {
  provider = aws.apne2
  statement_id           = "AllowCloudFrontInvokeFunctionUrl"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = "arn:aws:lambda:ap-northeast-2:000000000000:function:advertisement-redirect"
  principal              = "cloudfront.amazonaws.com"
  source_arn             = aws_cloudfront_distribution.advertisement_redirect.arn
  function_url_auth_type = "AWS_IAM"
}
