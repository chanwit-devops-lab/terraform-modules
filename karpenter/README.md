# karpenter

Creates what Karpenter needs in AWS: a role for the controller, a role for its
nodes, and the queue that announces Spot interruptions. Argo CD installs the
Karpenter chart itself.

```hcl
module "karpenter" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//karpenter?ref=1.3.0"

  cluster_name = module.cluster.name
}
```

| Input | Default | Description |
|---|---|---|
| `cluster_name` | required | Cluster created by [`eks-cluster`](../eks-cluster) |
| `service_account` | `karpenter` in `kube-system` | Service account the chart runs as |
| `tags` | `{}` | Tags for every resource |

| Output | Use it for |
|---|---|
| `queue_name` | Chart value `settings.interruptionQueue` |
| `node_iam_role_name` | `spec.role` of the `EC2NodeClass` |
| `iam_role_arn` | Reference only |

The `EC2NodeClass` finds subnets and security groups by the tag
`karpenter.sh/discovery: <cluster name>`, which `eks-cluster` sets.

It has never been applied. The tests run against a mocked AWS.
