output "cluster_name" {
  value       = aws_eks_cluster.this.name
  description = "EKS cluster name."
}

output "cluster_security_group_id" {
  value       = aws_security_group.eks_cluster.id
  description = "EKS cluster security group ID."
}

output "node_security_group_id" {
  value       = aws_security_group.node.id
  description = "Security group ID for all nodes."
}

output "eks_cluster_primary_security_group_id" {
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
  description = "The security group created by EKS for the cluster."
}

output "node_instance_profile_name" {
  value       = length(aws_iam_instance_profile.this) > 0 ? aws_iam_instance_profile.this[0].name : null
  description = "The name of the IAM instance profile for nodes."
}

output "node_role_arn" {
  value       = aws_iam_role.eks_node.arn
  description = "The ARN of the IAM role for nodes."
}

output "oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.this.arn
  description = "The ARN of the OIDC provider for the cluster."
}

output "cluster_endpoint" {
  value       = aws_eks_cluster.this.endpoint
  description = "The endpoint for the EKS cluster."
}

output "cluster_certificate_authority_data" {
  value       = aws_eks_cluster.this.certificate_authority[0].data
  description = "The base64 encoded certificate authority data for the EKS cluster."
}
