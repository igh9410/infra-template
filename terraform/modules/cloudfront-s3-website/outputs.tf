output "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution."
  value       = aws_cloudfront_distribution.this.arn
}

output "website_bucket_name" {
  description = "Name of the managed S3 website bucket."
  value       = aws_s3_bucket.website.bucket
}

output "website_bucket_arn" {
  description = "ARN of the managed S3 website bucket."
  value       = aws_s3_bucket.website.arn
}

output "website_bucket_regional_domain_name" {
  description = "Regional domain name of the managed S3 website bucket."
  value       = aws_s3_bucket.website.bucket_regional_domain_name
}

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution."
  value       = aws_cloudfront_distribution.this.id
}

output "cloudfront_distribution_domain_name" {
  description = "Domain name assigned by CloudFront."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "cloudfront_distribution_hosted_zone_id" {
  description = "Route53 hosted zone ID for CloudFront alias targets."
  value       = aws_cloudfront_distribution.this.hosted_zone_id
}

output "root_to_www_function_arn" {
  description = "ARN of CloudFront Function used for root-to-www redirect."
  value       = try(aws_cloudfront_function.root_to_www[0].arn, null)
}
