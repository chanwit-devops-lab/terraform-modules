output "name" {
  description = "Cluster name."
  value       = kind_cluster.this.name
}

output "kubeconfig_path" {
  description = "Path of the kubeconfig file for this cluster."
  value       = kind_cluster.this.kubeconfig_path
}

output "endpoint" {
  description = "API server URL as seen from the host."
  value       = kind_cluster.this.endpoint
}

output "internal_endpoint" {
  description = "API server URL as seen from other kind clusters on the same Docker network."
  value       = "https://${kind_cluster.this.name}-control-plane:6443"
}

output "cluster_ca_certificate" {
  description = "CA of the API server (PEM)."
  value       = kind_cluster.this.cluster_ca_certificate
}

output "client_certificate" {
  description = "Admin client certificate (PEM)."
  value       = kind_cluster.this.client_certificate
  sensitive   = true
}

output "client_key" {
  description = "Admin client key (PEM)."
  value       = kind_cluster.this.client_key
  sensitive   = true
}
