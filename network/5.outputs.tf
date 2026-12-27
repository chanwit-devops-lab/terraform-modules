output "vpc_id" {
  description = "VPC."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Subnets for nodes and databases. They reach the internet through NAT."
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "Subnets for internet-facing load balancers."
  value       = module.vpc.public_subnets
}
