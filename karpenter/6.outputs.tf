output "queue_name" {
  description = "Queue that announces Spot interruptions. Chart value settings.interruptionQueue."
  value       = module.karpenter.queue_name
}

output "node_iam_role_name" {
  description = "Role of the nodes Karpenter creates. Goes in EC2NodeClass spec.role."
  value       = module.karpenter.node_iam_role_name
}

output "iam_role_arn" {
  description = "Role of the Karpenter controller."
  value       = module.karpenter.iam_role_arn
}
