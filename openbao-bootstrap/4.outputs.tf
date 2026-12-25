output "namespace" {
  description = "Namespace OpenBao runs in."
  value       = kubernetes_namespace_v1.openbao.metadata[0].name
}

output "unseal_secret_name" {
  description = "Secret to mount in the OpenBao pod. The key is in unseal.key."
  value       = kubernetes_secret_v1.unseal.metadata[0].name
}
