locals {
  zone_id                = "Z090720851XP4ZUBD9N9"
  cloudfront_zone_id     = "Z2FDTNDATAQYW2"
  vercel_wildcard_target = "cname.vercel-dns-016.com."                     # 스샷 그대로
  google_verify_txt      = "google-site-verification=ekoioovlrjkmUqxT3..." # 너 값 그대로
}

data "aws_lb" "dev_api_alb" {
  provider = aws.apne2
  name     = "dev-my-project-api-alb"
}

# apex my-project.com -> dev frontend CloudFront
resource "aws_route53_record" "apex_cloudfront_a" {
  zone_id         = local.zone_id
  name            = "" # apex
  type            = "A"
  allow_overwrite = true

  alias {
    name                   = data.terraform_remote_state.my-project_web_frontend_dev.outputs.cloudfront_distribution_domain_name
    zone_id                = local.cloudfront_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "apex_cloudfront_aaaa" {
  zone_id         = local.zone_id
  name            = "" # apex
  type            = "AAAA"
  allow_overwrite = true

  alias {
    name                   = data.terraform_remote_state.my-project_web_frontend_dev.outputs.cloudfront_distribution_domain_name
    zone_id                = local.cloudfront_zone_id
    evaluate_target_health = false
  }
}

# * (wildcard) -> Vercel cname
/*resource "aws_route53_record" "wildcard" {
  zone_id         = local.zone_id
  name            = "*"
  type            = "CNAME"
  ttl             = 60
  records         = [local.vercel_wildcard_target]
  allow_overwrite = true
} */
# * (wildcard) -> Vercel cname

/*resource "aws_route53_record" "wildcard" {

  zone_id         = local.zone_id

  name            = "*"

  type            = "CNAME"

  ttl             = 60

  records         = [local.vercel_wildcard_target]

  allow_overwrite = true

} */

resource "aws_route53_record" "www_my-project_com" {
  zone_id         = local.zone_id
  name            = "www"
  type            = "CNAME"
  ttl             = 60
  records         = [local.vercel_wildcard_target]
  allow_overwrite = true
}

# dev-api CNAME -> ALB
resource "aws_route53_record" "dev_api" {
  zone_id = local.zone_id
  name    = "dev-api"
  type    = "A"
  alias {
    name                   = "dualstack.dev-my-project-api-alb-1167672464.ap-northeast-2.elb.amazonaws.com"
    zone_id                = data.aws_lb.dev_api_alb.zone_id
    evaluate_target_health = true
  }
}

# MX (Priority 1)  (스샷 그대로)
resource "aws_route53_record" "mx" {
  zone_id         = local.zone_id
  name            = "" # apex
  type            = "MX"
  ttl             = 60
  records         = ["1 smtp.google.com."]
  allow_overwrite = true
}

# TXT (google-site-verification=...) (스샷 그대로)
resource "aws_route53_record" "google_verify" {
  zone_id         = local.zone_id
  name            = "" # apex
  type            = "TXT"
  ttl             = 60
  records         = [local.google_verify_txt]
  allow_overwrite = true
}

# CAA (스샷 그대로)  ⚠️ 아래 주의사항 꼭 읽어
resource "aws_route53_record" "caa" {
  zone_id         = local.zone_id
  name            = "" # apex
  type            = "CAA"
  ttl             = 60
  records         = ["0 issue \"amazon.com\"", "0 issue \"letsencrypt.org\""]
  allow_overwrite = true
}
