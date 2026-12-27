module "eks" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-eks.git?ref=f057d60777dce405957db9afe9a22cac1783a365" # v21.31.0

  name               = var.name
  kubernetes_version = var.kubernetes_version

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  endpoint_public_access       = true
  endpoint_public_access_cidrs = var.api_allowed_cidrs

  authentication_mode                      = "API"
  enable_cluster_creator_admin_permissions = true

  # Workloads get AWS permissions through EKS Pod Identity, not IRSA.
  enable_irsa = false

  # EKS already encrypts secrets with a key AWS owns. A key of our own costs
  # money every month.
  create_kms_key    = false
  encryption_config = null

  cloudwatch_log_group_retention_in_days = 7

  addons = {
    vpc-cni                = { before_compute = true }
    eks-pod-identity-agent = { before_compute = true }
    kube-proxy             = {}
    coredns                = {}
  }

  eks_managed_node_groups = {
    system = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = var.system_nodes.instance_types
      min_size       = var.system_nodes.size
      max_size       = var.system_nodes.size + 1 # room for a rolling update
      desired_size   = var.system_nodes.size
      labels         = { pool = "system" }
    }
  }

  # Karpenter gives its nodes the security group with this tag.
  node_security_group_tags = { "karpenter.sh/discovery" = var.name }
  tags                     = var.tags
}
