# eks-cluster

Creates an EKS cluster in an existing VPC, with a small fixed node group. Create
the VPC with [`network`](../network), and add [`karpenter`](../karpenter) to get
nodes for the workloads.

```hcl
module "cluster" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//eks-cluster?ref=2.0.0"

  name              = "app-prod"
  vpc_id            = data.aws_vpc.this.id
  subnet_ids        = data.aws_subnets.private.ids
  api_allowed_cidrs = ["203.0.113.10/32"]
}
```

| Input | Default | Description |
|---|---|---|
| `name` | required | Cluster name |
| `vpc_id` | required | VPC the cluster joins |
| `subnet_ids` | required | Private subnets in at least 2 zones |
| `api_allowed_cidrs` | required | Public addresses that may reach the API server |
| `kubernetes_version` | `1.35` | `1.35`, `1.36` or `1.37` |
| `system_nodes` | 2 x `m7i-flex.large` | Fixed node group |
| `tags` | `{}` | Tags for every resource |

| Output | Description |
|---|---|
| `name`, `endpoint`, `cluster_ca_certificate` | Cluster access |

## Know before you use it

- **It has never been applied.** The tests run against a mocked AWS, which does
  not prove that AWS accepts the configuration.
- It costs money while it exists: the control plane and the nodes are billed by
  the hour.
- The private subnets need a way to the internet, or the nodes cannot join.
