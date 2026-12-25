output "namespace" {
  description = "Namespace Argo CD runs in."
  value       = kubernetes_namespace_v1.argocd.metadata[0].name
}

output "registered_clusters" {
  description = "Destination names Argo CD can deploy to."
  value       = sort(keys(kubernetes_secret_v1.cluster))
}
