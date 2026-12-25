resource "vault_mount" "secret" {
  path        = "secret"
  type        = "kv-v2"
  description = "Secrets, grouped by the cluster that reads them"
}

resource "vault_auth_backend" "cluster" {
  for_each = var.clusters

  type = "kubernetes"
  path = "kubernetes-${each.key}"
}

resource "vault_kubernetes_auth_backend_config" "cluster" {
  for_each = var.clusters

  backend            = vault_auth_backend.cluster[each.key].path
  kubernetes_host    = each.value.kubernetes_host
  kubernetes_ca_cert = each.value.ca_certificate

  # Ask each cluster with the caller's own token, not with OpenBao's.
  disable_local_ca_jwt = true
}

resource "vault_policy" "read" {
  for_each = var.clusters

  name   = "read-${each.key}"
  policy = <<-EOT
    path "${vault_mount.secret.path}/data/${each.key}/*" {
      capabilities = ["read"]
    }
    path "${vault_mount.secret.path}/metadata/${each.key}/*" {
      capabilities = ["read"]
    }
  EOT
}

resource "vault_kubernetes_auth_backend_role" "external_secrets" {
  for_each = var.clusters

  backend                          = vault_auth_backend.cluster[each.key].path
  role_name                        = "external-secrets"
  bound_service_account_names      = [var.external_secrets.service_account]
  bound_service_account_namespaces = [var.external_secrets.namespace]
  audience                         = "openbao"
  token_policies                   = [vault_policy.read[each.key].name]
  token_ttl                        = 600
}

# Ephemeral and write-only, so the values are never in the state or a plan.
ephemeral "random_password" "generated" {
  for_each = local.generated_values

  length  = each.value
  special = false
}

resource "vault_kv_secret_v2" "generated" {
  for_each = var.generated_secrets

  mount        = vault_mount.secret.path
  name         = each.key
  disable_read = true

  data_json_wo = jsonencode({
    for key in keys(each.value.values) : key => ephemeral.random_password.generated["${each.key}/${key}"].result
  })
  data_json_wo_version = each.value.revision
}

resource "vault_kv_secret_v2" "supplied" {
  for_each = var.supplied_secrets

  mount        = vault_mount.secret.path
  name         = each.key
  disable_read = true

  data_json_wo         = jsonencode(var.supplied_values[each.key])
  data_json_wo_version = each.value.revision
}
