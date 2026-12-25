# eks-cluster

Creates an EKS cluster in its own VPC, with a small fixed node group. Use it
with [`karpenter`](../karpenter), which adds nodes for the workloads.

```hcl
module "cluster" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//eks-cluster?ref=1.3.0"

  name               = "app-prod"
  availability_zones = ["ap-southeast-1a", "ap-southeast-1b"]
  api_allowed_cidrs  = ["203.0.113.10/32"]
}
```

| Input | Default | Description |
|---|---|---|
| `name` | required | Cluster and VPC name |
| `availability_zones` | required | 2 or 3 zones |
| `api_allowed_cidrs` | required | Public addresses that may reach the API server |
| `kubernetes_version` | `1.35` | `1.35`, `1.36` or `1.37` |
| `vpc_cidr` | `10.40.0.0/16` | /18 or larger |
| `nat_gateway_per_zone` | `false` | One NAT gateway per zone instead of one shared |
| `system_nodes` | 2 x `m7i-flex.large` | Fixed node group |
| `tags` | `{}` | Tags for every resource |

| Output | Description |
|---|---|
| `name`, `endpoint`, `cluster_ca_certificate` | Cluster access |
| `vpc_id`, `private_subnet_ids` | Network |

## Know before you use it

- **It has never been applied.** The tests run against a mocked AWS, which does
  not prove that AWS accepts the configuration.
- It costs money while it exists: the control plane, the nodes and the NAT
  gateway are all billed by the hour.
- Delete the Karpenter `NodePool` before `terraform destroy`. Terraform does not
  know the nodes Karpenter created, and they keep the VPC from being deleted.
- With one NAT gateway, losing its zone cuts internet access for every node.
