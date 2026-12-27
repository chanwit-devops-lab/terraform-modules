resource "helm_release" "node_pool" {
  name      = "node-pool"
  namespace = var.service_account.namespace
  chart     = "${path.module}/charts/node-pool"

  # On destroy, Helm waits until the EC2NodeClass is gone, and Karpenter keeps
  # that until its last node has been terminated.
  wait    = true
  timeout = 1200

  values = [yamlencode({
    clusterName   = var.cluster_name
    nodeRole      = module.karpenter.node_iam_role_name
    subnetIds     = var.subnet_ids
    instanceTypes = var.nodes.instance_types
    maxCpu        = var.nodes.max_cpu
    tags          = var.tags
  })]

  depends_on = [helm_release.karpenter]
}
