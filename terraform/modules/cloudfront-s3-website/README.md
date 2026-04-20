# cloudfront-s3-website module

Deploys a static website served from S3 through CloudFront, with:

- Managed S3 bucket creation for static assets
- OAC-based private S3 access
- TLS certificate and SSL method selection
- CloudFront price class selection
- Per-directory cache behavior support
- Optional Route53 alias record creation
- Optional root-domain to `www` redirect (for production)

## Example: production (`my-project.com` -> `www.my-project.com`)

```hcl
module "website_cdn" {
  source = "../../modules/cloudfront-s3-website"

  name           = "prod-my-project-web-frontend"
  aliases        = ["www.my-project.com", "my-project.com"]
  s3_bucket_name = "prod-my-project-web-frontend"

  acm_certificate_arn      = "arn:aws:acm:us-east-1:000000000000:certificate/xxxx"
  ssl_support_method       = "sni-only"
  minimum_protocol_version = "TLSv1.2_2021"
  price_class              = "PriceClass_200"

  redirect_root_to_www = true
  root_domain          = "my-project.com"
  www_domain           = "www.my-project.com"

  create_route53_alias_records = true
  route53_zone_id              = "ZXXXXXXXXXXXXX"
}
```

## Example: non-production (`dev.my-project.com` / `qa.my-project.com`)

```hcl
module "website_cdn" {
  source = "../../modules/cloudfront-s3-website"

  name           = "dev-my-project-web-frontend"
  aliases        = ["dev.my-project.com"]
  s3_bucket_name = "dev-my-project-web-frontend"

  acm_certificate_arn      = "arn:aws:acm:us-east-1:000000000000:certificate/xxxx"
  ssl_support_method       = "sni-only"
  minimum_protocol_version = "TLSv1.2_2021"
  price_class              = "PriceClass_100"

  redirect_root_to_www = false

  # Optional: create Route53 records for only a subset of aliases.
  route53_record_names = ["dev.my-project.com"]
}
```

## Per-directory cache behavior input

Use `ordered_cache_behaviors` for path-specific cache policies:

```hcl
ordered_cache_behaviors = [
  {
    path_pattern    = "/assets/*"
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  },
  {
    path_pattern    = "/api/*"
    cache_policy_id = "413f1600-86f5-47e4-b5ef-4d8a154ddc23"
  }
]
```

The module output `cloudfront_distribution_arn` returns the distribution ARN.
