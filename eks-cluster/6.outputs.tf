output "name" {
  description = "Cluster name."
  value       = module.eks.cluster_name
}

output "endpoint" {
  description = "API server URL."
  value       = module.eks.cluster_endpoint
}

output "cluster_ca_certificate" {
  description = "CA of the API server (PEM)."
  value       = base64decode(module.eks.cluster_certificate_authority_data)
}

output "vpc_id" {
  description = "VPC of the cluster."
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Subnets the nodes run in."
  value       = module.vpc.private_subnets
}
