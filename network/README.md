# network

Creates a VPC with public and private subnets and NAT. Clusters and databases
join it, so it has its own state and outlives them.

```hcl
module "network" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//network?ref=2.0.0"

  name               = "prod"
  cidr               = "10.40.0.0/16"
  availability_zones = ["ap-southeast-1a", "ap-southeast-1b"]
}
```

Consumers in another state look it up by name:

```hcl
data "aws_vpc" "this" {
  tags = { Name = "prod" }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.this.id]
  }
  tags = { tier = "private" }
}
```

| Input | Default | Description |
|---|---|---|
| `name` | required | VPC name, used for the lookup above |
| `cidr` | required | /18 or larger. Must not overlap networks it may be connected to |
| `availability_zones` | required | 2 or 3 zones |
| `nat_gateway_per_zone` | `false` | One NAT gateway per zone instead of one shared |
| `tags` | `{}` | Tags for every resource |

| Output | Description |
|---|---|
| `vpc_id` | VPC |
| `private_subnet_ids` | Subnets for nodes and databases |
| `public_subnet_ids` | Subnets for internet-facing load balancers |

## Know before you use it

- **It has never been applied.** The tests run against a mocked AWS.
- The NAT gateway is billed by the hour, even when nothing uses the network.
- With one NAT gateway, losing its zone cuts internet access for every private subnet.
