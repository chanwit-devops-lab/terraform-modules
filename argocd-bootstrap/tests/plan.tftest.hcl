mock_provider "helm" {}
mock_provider "kubernetes" {}

variables {
  chart_version      = "1.2.3"
  apps_chart_version = "1.2.3"
  node_port          = 30100
  gitops_repo_url    = "https://example.com/org/gitops.git"
  clusters = {
    gitops      = {}
    app-nonprod = { server = "https://app-nonprod:6443", labels = { env = "nonprod" } }
  }
  cluster_credentials = {
    app-nonprod = { ca_certificate = "ca", client_certificate = "cert", client_key = "key" }
  }
}

run "registers_every_cluster" {
  command = plan

  assert {
    condition     = kubernetes_secret_v1.cluster["gitops"].data.server == "https://kubernetes.default.svc"
    error_message = "The local cluster must use the in-cluster address."
  }

  assert {
    condition     = jsondecode(kubernetes_secret_v1.cluster["app-nonprod"].data.config).tlsClientConfig.insecure == false
    error_message = "TLS verification must stay on for remote clusters."
  }

  assert {
    condition     = kubernetes_secret_v1.cluster["app-nonprod"].metadata[0].labels["argocd.argoproj.io/secret-type"] == "cluster"
    error_message = "Argo CD finds clusters through this label."
  }

  assert {
    condition     = length(kubernetes_config_map_v1.ca_bundle) == 0
    error_message = "No CA ConfigMap is expected without ca_bundle."
  }
}

run "mounts_the_ca_bundle" {
  command = plan

  variables {
    ca_bundle = "PEM"
  }

  assert {
    condition     = strcontains(helm_release.argocd.values[0], "GIT_SSL_CAINFO")
    error_message = "The repo server must use the bundle for Git."
  }
}

run "rejects_two_local_clusters" {
  command         = plan
  expect_failures = [var.clusters]

  variables {
    clusters = { a = {}, b = {} }
  }
}
