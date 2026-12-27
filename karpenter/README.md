# karpenter

Runs Karpenter on an EKS cluster: its AWS roles and interruption queue, the
chart, and one node pool. The caller configures the `helm` provider for the
cluster.

```hcl
module "karpenter" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//karpenter?ref=2.0.0"

  cluster_name  = module.cluster.name
  subnet_ids    = data.aws_subnets.private.ids
  chart_version = "1.16.0"
  nodes = {
    instance_types = ["m7i-flex.large"]
    max_cpu        = 4
  }
}
```

| Input | Default | Description |
|---|---|---|
| `cluster_name` | required | The `name` output of [`eks-cluster`](../eks-cluster), so that Karpenter is removed before the cluster |
| `subnet_ids` | required | Private subnets for the new nodes |
| `chart_version` | required | Karpenter chart version |
| `nodes` | required | Instance types, and the most vCPUs all its nodes may have together |
| `service_account` | `karpenter` in `kube-system` | Service account the chart runs as |
| `tags` | `{}` | Tags for every resource, including the nodes |

| Output | Description |
|---|---|
| `queue_name` | Queue that announces Spot interruptions |
| `node_iam_role_name` | Role of the nodes |
| `iam_role_arn` | Role of the controller |

The nodes use the security group tagged `karpenter.sh/discovery: <cluster name>`,
which `eks-cluster` creates.

Terraform installs the chart, not Argo CD, so that `terraform destroy` removes
Karpenter's nodes first. Nodes it leaves behind keep costing money.

It has never been applied to AWS. The tests run against a mocked AWS.
