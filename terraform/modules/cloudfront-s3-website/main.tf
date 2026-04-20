locals {
  s3_origin_id         = "${var.name}-s3-origin"
  route53_record_names = var.route53_record_names == null ? var.aliases : var.route53_record_names
  alias_record_names   = { for alias in local.route53_record_names : alias => alias }
}

resource "aws_s3_bucket" "website" {
  bucket        = var.s3_bucket_name
  force_destroy = var.s3_force_destroy
  tags          = var.tags
}

resource "aws_s3_bucket_public_access_block" "website" {
  bucket = aws_s3_bucket.website.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "website" {
  bucket = aws_s3_bucket.website.id

  rule {
    object_ownership = var.s3_object_ownership
  }
}

resource "aws_s3_bucket_versioning" "website" {
  bucket = aws_s3_bucket.website.id

  versioning_configuration {
    status = var.s3_versioning_enabled ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "website" {
  count = var.s3_enable_default_encryption ? 1 : 0

  bucket = aws_s3_bucket.website.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_cloudfront_origin_access_control" "this" {
  name                              = "${var.name}-oac"
  description                       = "OAC for ${aws_s3_bucket.website.bucket}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_function" "root_to_www" {
  count = var.redirect_root_to_www ? 1 : 0

  name    = "${var.name}-root-to-www"
  runtime = "cloudfront-js-2.0"
  publish = true
  comment = "Redirect ${var.root_domain} to ${var.www_domain}"
  code = templatefile("${path.module}/templates/root-to-www.js.tftpl", {
    root_domain = var.root_domain
    www_domain  = var.www_domain
  })
}

resource "aws_cloudfront_distribution" "this" {
  enabled             = var.enabled
  comment             = var.comment
  aliases             = var.aliases
  default_root_object = var.default_root_object
  is_ipv6_enabled     = var.is_ipv6_enabled
  http_version        = var.http_version
  price_class         = var.price_class
  wait_for_deployment = var.wait_for_deployment

  origin {
    domain_name              = aws_s3_bucket.website.bucket_regional_domain_name
    origin_id                = local.s3_origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.this.id

    s3_origin_config {
      origin_access_identity = ""
    }
  }

  default_cache_behavior {
    target_origin_id           = local.s3_origin_id
    viewer_protocol_policy     = var.default_viewer_protocol_policy
    allowed_methods            = var.default_allowed_methods
    cached_methods             = var.default_cached_methods
    compress                   = var.default_compress
    cache_policy_id            = var.default_cache_policy_id
    origin_request_policy_id   = var.default_origin_request_policy_id
    response_headers_policy_id = var.default_response_headers_policy_id

    dynamic "function_association" {
      for_each = var.redirect_root_to_www ? [1] : []
      content {
        event_type   = "viewer-request"
        function_arn = aws_cloudfront_function.root_to_www[0].arn
      }
    }
  }

  dynamic "ordered_cache_behavior" {
    for_each = var.ordered_cache_behaviors
    content {
      path_pattern               = ordered_cache_behavior.value.path_pattern
      target_origin_id           = local.s3_origin_id
      viewer_protocol_policy     = ordered_cache_behavior.value.viewer_protocol_policy
      allowed_methods            = ordered_cache_behavior.value.allowed_methods
      cached_methods             = ordered_cache_behavior.value.cached_methods
      compress                   = ordered_cache_behavior.value.compress
      cache_policy_id            = ordered_cache_behavior.value.cache_policy_id
      origin_request_policy_id   = try(ordered_cache_behavior.value.origin_request_policy_id, null)
      response_headers_policy_id = try(ordered_cache_behavior.value.response_headers_policy_id, null)

      dynamic "function_association" {
        for_each = var.redirect_root_to_www ? [1] : []
        content {
          event_type   = "viewer-request"
          function_arn = aws_cloudfront_function.root_to_www[0].arn
        }
      }
    }
  }

  dynamic "custom_error_response" {
    for_each = var.spa_mode ? toset([403, 404]) : toset([])
    content {
      error_code            = custom_error_response.value
      response_code         = 200
      response_page_path    = var.spa_index_document
      error_caching_min_ttl = 0
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = var.geo_restriction_type
      locations        = var.geo_restriction_type == "none" ? [] : var.geo_restriction_locations
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = var.use_cloudfront_default_certificate
    acm_certificate_arn            = var.use_cloudfront_default_certificate ? null : var.acm_certificate_arn
    ssl_support_method             = var.use_cloudfront_default_certificate ? null : var.ssl_support_method
    minimum_protocol_version       = var.use_cloudfront_default_certificate ? null : var.minimum_protocol_version
  }

  tags = var.tags
}

data "aws_iam_policy_document" "oac_bucket" {
  count = var.attach_bucket_policy ? 1 : 0

  statement {
    sid     = "AllowCloudFrontServicePrincipalReadOnly"
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = [
      "${aws_s3_bucket.website.arn}/*"
    ]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.this.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "this" {
  count = var.attach_bucket_policy ? 1 : 0

  bucket = aws_s3_bucket.website.id
  policy = data.aws_iam_policy_document.oac_bucket[0].json
}

resource "aws_route53_record" "alias_a" {
  for_each = var.create_route53_alias_records ? local.alias_record_names : {}

  zone_id         = var.route53_zone_id
  name            = each.value
  type            = "A"
  allow_overwrite = var.route53_allow_overwrite

  alias {
    name                   = aws_cloudfront_distribution.this.domain_name
    zone_id                = aws_cloudfront_distribution.this.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "alias_aaaa" {
  for_each = var.create_route53_alias_records ? local.alias_record_names : {}

  zone_id         = var.route53_zone_id
  name            = each.value
  type            = "AAAA"
  allow_overwrite = var.route53_allow_overwrite

  alias {
    name                   = aws_cloudfront_distribution.this.domain_name
    zone_id                = aws_cloudfront_distribution.this.hosted_zone_id
    evaluate_target_health = false
  }
}
