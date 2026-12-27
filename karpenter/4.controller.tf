# Terraform installs the chart and the node pool, not Argo CD, so that
# `terraform destroy` removes the nodes Karpenter created before it removes the
# cluster.
resource "helm_release" "karpenter" {
  name       = "karpenter"
  namespace  = var.service_account.namespace
  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter"
  version    = var.chart_version
  timeout    = 600

  values = [yamlencode({
    settings = {
      clusterName       = var.cluster_name
      interruptionQueue = module.karpenter.queue_name
    }
    serviceAccount = { name = var.service_account.name }
    controller = {
      resources = {
        requests = { cpu = "250m", memory = "512Mi" }
        limits   = { memory = "1Gi" }
      }
    }
  })]

  depends_on = [module.karpenter]
}
