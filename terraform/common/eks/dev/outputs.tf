output "cluster_endpoint" {
  value       = module.eks.cluster_endpoint
  description = "The endpoint for the EKS cluster."
}

output "http_target_group_arn" {
  value       = aws_lb_target_group.cluster_alb_http_target_group.arn
  description = "The ARN of the EKS Cluster ALB target group. (To be used in TargetGroupBinding)"
}

output "cluster_certificate_authority_data" {
  value       = module.eks.cluster_certificate_authority_data
  description = "The certificate authority data for the EKS cluster."
}

output "cluster_name" {
  value       = module.eks.cluster_name
  description = "The name of the EKS cluster."
}