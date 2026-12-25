resource "kubernetes_namespace_v1" "openbao" {
  metadata {
    name = var.namespace
  }
}

# OpenBao encrypts its storage with this key. Losing it loses every secret.
resource "random_bytes" "unseal" {
  length = 32
}

resource "kubernetes_secret_v1" "unseal" {
  metadata {
    name      = "openbao-unseal"
    namespace = kubernetes_namespace_v1.openbao.metadata[0].name
  }

  binary_data = {
    "unseal.key" = random_bytes.unseal.base64
  }
}

resource "kubernetes_service_account_v1" "admin" {
  metadata {
    name      = var.admin_service_account
    namespace = kubernetes_namespace_v1.openbao.metadata[0].name
  }

  automount_service_account_token = false
}
