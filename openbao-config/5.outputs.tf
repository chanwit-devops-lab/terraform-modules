output "auth_mount_paths" {
  description = "Auth mount each cluster's External Secrets logs in to."
  value       = { for name, backend in vault_auth_backend.cluster : name => backend.path }
}

output "secret_names" {
  description = "Generated secrets, without their values."
  value       = sort(keys(vault_kv_secret_v2.generated))
}
