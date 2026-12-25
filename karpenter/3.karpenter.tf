module "karpenter" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-eks.git//modules/karpenter?ref=f057d60777dce405957db9afe9a22cac1783a365" # v21.31.0

  cluster_name    = var.cluster_name
  namespace       = var.service_account.namespace
  service_account = var.service_account.name

  iam_role_name                 = "${var.cluster_name}-karpenter"
  iam_role_use_name_prefix      = false
  iam_policy_name               = "${var.cluster_name}-karpenter"
  iam_policy_use_name_prefix    = false
  node_iam_role_name            = "${var.cluster_name}-karpenter-node"
  node_iam_role_use_name_prefix = false
  queue_name                    = "${var.cluster_name}-karpenter"

  tags = var.tags
}
