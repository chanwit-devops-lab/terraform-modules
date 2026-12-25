locals {
  ca_mount_path = "/etc/devops-lab-ca"
  ca_file       = "${local.ca_mount_path}/ca-bundle.pem"

  # Empty lists are the chart defaults, so this adds nothing without a bundle.
  repo_server = {
    env = [for name in ["SSL_CERT_FILE", "GIT_SSL_CAINFO"] : { name = name, value = local.ca_file } if var.ca_bundle != null]
    volumes = [for name in ["ca-bundle"] : {
      name      = name
      configMap = { name = name }
    } if var.ca_bundle != null]
    volumeMounts = [for name in ["ca-bundle"] : {
      name      = name
      mountPath = local.ca_mount_path
      readOnly  = true
    } if var.ca_bundle != null]
  }

  # Only what the first sync needs. The full values live in the gitops repo.
  values = {
    configs    = { params = { "server.insecure" = true } }
    dex        = { enabled = false }
    repoServer = local.repo_server
    server = {
      service = {
        type         = "NodePort"
        nodePortHttp = var.node_port
      }
    }
  }

  root_application = {
    applications = {
      root = {
        namespace  = kubernetes_namespace_v1.argocd.metadata[0].name
        project    = "default"
        finalizers = []
        source = {
          repoURL        = var.gitops_repo_url
          targetRevision = var.gitops_revision
          path           = var.gitops_path
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = kubernetes_namespace_v1.argocd.metadata[0].name
        }
        syncPolicy = {
          automated = { prune = true, selfHeal = true }
          retry     = { limit = 10, backoff = { duration = "10s", factor = 2, maxDuration = "3m" } }
        }
      }
    }
  }
}
