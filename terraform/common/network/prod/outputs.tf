output "vpc_id" {
  value       = module.vpc.vpc_id
  description = "VPC ID for prod."
}

output "public_subnets" {
  value       = module.vpc.public_subnets
  description = "Public subnet IDs for prod."
}

output "private_subnets" {
  value       = module.vpc.private_subnets
  description = "Private subnet IDs for prod."
}

output "database_subnets" {
  value       = module.vpc.database_subnets
  description = "Database subnet IDs for prod."
}

output "elasticache_subnets" {
  value       = module.vpc.elasticache_subnets
  description = "Elasticache subnet IDs for prod."
}