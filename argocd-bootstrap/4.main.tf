resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = "argocd"
  }
}

resource "kubernetes_config_map_v1" "ca_bundle" {
  count = var.ca_bundle == null ? 0 : 1

  metadata {
    name      = "ca-bundle"
    namespace = kubernetes_namespace_v1.argocd.metadata[0].name
  }

  data = {
    "ca-bundle.pem" = var.ca_bundle
  }
}

resource "helm_release" "argocd" {
  name       = "argocd"
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.chart_version
  values     = [yamlencode(local.values)]
  timeout    = 600

  # After the first sync Argo CD manages itself from the gitops repo.
  lifecycle {
    ignore_changes = [version, values]
  }

  depends_on = [kubernetes_config_map_v1.ca_bundle]
}

resource "kubernetes_secret_v1" "cluster" {
  for_each = var.clusters

  metadata {
    name      = "cluster-${each.key}"
    namespace = kubernetes_namespace_v1.argocd.metadata[0].name
    labels    = merge(each.value.labels, { "argocd.argoproj.io/secret-type" = "cluster" })
  }

  data = {
    name   = each.key
    server = coalesce(each.value.server, "https://kubernetes.default.svc")
    config = jsonencode({
      tlsClientConfig = merge(
        { insecure = false },
        each.value.server == null ? {} : {
          caData   = base64encode(var.cluster_credentials[each.key].ca_certificate)
          certData = base64encode(var.cluster_credentials[each.key].client_certificate)
          keyData  = base64encode(var.cluster_credentials[each.key].client_key)
        }
      )
    })
  }
}

resource "helm_release" "root" {
  name       = "argocd-root"
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = var.apps_chart_version
  values     = [yamlencode(local.root_application)]

  depends_on = [helm_release.argocd, kubernetes_secret_v1.cluster]
}
