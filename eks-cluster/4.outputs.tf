output "name" {
  description = "Cluster name. Ready once the nodes and add-ons are, so whatever uses it is created after them and destroyed before them."
  value       = module.eks.cluster_name
  depends_on  = [module.eks]
}

output "endpoint" {
  description = "API server URL."
  value       = module.eks.cluster_endpoint
}

output "cluster_ca_certificate" {
  description = "CA of the API server (PEM)."
  value       = base64decode(module.eks.cluster_certificate_authority_data)
}
