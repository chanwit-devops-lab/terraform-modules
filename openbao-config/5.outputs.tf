output "auth_mount_paths" {
  description = "Auth mount each cluster's External Secrets logs in to."
  value       = { for name, backend in vault_auth_backend.cluster : name => backend.path }
}

output "secret_names" {
  description = "Generated and supplied secrets, without their values."
  value       = sort(concat(keys(vault_kv_secret_v2.generated), keys(vault_kv_secret_v2.supplied)))
}
