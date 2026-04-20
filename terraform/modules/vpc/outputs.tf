output "id" {
  value       = aws_vpc.this.id
  description = "VPC ID."
}

output "secondary_cidr_block_association_ids" {
  value       = [for assoc in aws_vpc_ipv4_cidr_block_association.this : assoc.id]
  description = "List of association IDs for secondary CIDR blocks."
}

output "public_subnet_ids" {
  value       = [for s in aws_subnet.public : s.id]
  description = "Public subnet IDs."
}

output "public_subnet_azs" {
  value       = [for s in aws_subnet.public : s.availability_zone]
  description = "Public subnet AZs."
}

output "private_subnet_ids" {
  value       = [for s in aws_subnet.private : s.id]
  description = "Private subnet IDs."
}

output "private_subnet_azs" {
  value       = [for s in aws_subnet.private : s.availability_zone]
  description = "Private subnet AZs."
}

output "nat_gateway_id" {
  value       = aws_nat_gateway.regional[0].id
  description = "Regional NAT Gateway IDs (0 or 1)."
}
