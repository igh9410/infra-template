output "parameter_names" {
  value       = { for key, parameter in aws_ssm_parameter.this : key => parameter.name }
  description = "Created SSM parameter names keyed by input variable name."
}

output "parameter_arns" {
  value       = { for key, parameter in aws_ssm_parameter.this : key => parameter.arn }
  description = "Created SSM parameter ARNs keyed by input variable name."
}
