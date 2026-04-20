output "vpc_id" {
  value = module.vpc.id
}
output "nat_gateway_id" {
  value = module.vpc.nat_gateway_id
}