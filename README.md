# terraform-modules

Reusable Terraform modules for the DevOps lab. Modules hold no provider
configuration, backend, environment values or secrets. Consumers pin a tag.

| Module | Creates |
|---|---|
| [`kind-cluster`](kind-cluster) | A local Kubernetes cluster in Docker |

Releases follow semver. See [CHANGELOG.md](CHANGELOG.md).
