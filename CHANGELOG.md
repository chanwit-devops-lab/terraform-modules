# Changelog

## 2.0.0

- **Breaking**, `eks-cluster`: it no longer creates a VPC. Pass `vpc_id` and `subnet_ids`. `vpc_cidr`, `availability_zones`, `nat_gateway_per_zone` and the network outputs are gone.
- **Breaking**, `karpenter`: it now installs the chart and the node pool, so it needs the `helm` provider, `subnet_ids`, `chart_version` and `nodes`.
- Add `network` and `budget`.
- The other modules are unchanged since 1.4.0. None of the AWS modules has been applied yet.

## 1.4.0

- `openbao-config`: add `supplied_secrets` and `supplied_values` for secrets issued elsewhere.

## 1.3.0

- Add `eks-cluster` and `karpenter`. Neither has been applied to AWS yet.

## 1.2.0

- Add `openbao-bootstrap` and `openbao-config`.

## 1.1.0

- Add `argocd-bootstrap`.

## 1.0.0

- Add `kind-cluster`.
