output "certificate_arn" {
  value       = aws_acm_certificate_validation.wildcard.certificate_arn
  description = "Validated ACM certificate ARN in prod account (ap-northeast-2)."
}

output "cloudfront_certificate_arn" {
  value       = aws_acm_certificate_validation.wildcard_cloudfront.certificate_arn
  description = "Validated ACM certificate ARN in prod account (us-east-1) for CloudFront."
}

output "certificate_domain_name" {
  value       = aws_acm_certificate.wildcard.domain_name
  description = "Primary domain name on ACM certificate."
}
