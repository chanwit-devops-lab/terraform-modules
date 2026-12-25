# terraform-modules

Reusable Terraform modules for the DevOps lab. Modules hold no provider
configuration, backend, environment values or secrets. Consumers pin a tag.

| Module | Creates |
|---|---|
| [`kind-cluster`](kind-cluster) | A local Kubernetes cluster in Docker |
| [`argocd-bootstrap`](argocd-bootstrap) | Argo CD, its cluster registrations and the root Application |
| [`openbao-bootstrap`](openbao-bootstrap) | Namespace, unseal key and admin account OpenBao needs before it starts |
| [`openbao-config`](openbao-config) | Secret store, per-cluster logins and generated secrets in OpenBao |
| [`eks-cluster`](eks-cluster) | An EKS cluster in its own VPC |
| [`karpenter`](karpenter) | Roles and queue Karpenter needs in AWS |

Releases follow semver. See [CHANGELOG.md](CHANGELOG.md).
