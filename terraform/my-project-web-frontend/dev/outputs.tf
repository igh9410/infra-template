output "cloudfront_distribution_arn" {
  value       = module.website_cdn.cloudfront_distribution_arn
  description = "ARN of the frontend CloudFront distribution."
}

output "cloudfront_distribution_domain_name" {
  value       = module.website_cdn.cloudfront_distribution_domain_name
  description = "CloudFront domain name for frontend traffic."
}

output "ssm_parameter_names" {
  value       = module.frontend_ssm_parameters.parameter_names
  description = "Created frontend SSM parameter names."
}
