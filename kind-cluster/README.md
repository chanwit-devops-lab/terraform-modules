# kind-cluster

Creates a kind cluster with node images pinned by digest, ports published on
loopback only, and an optional extra CA for networks with a TLS-inspecting proxy.

```hcl
module "cluster" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//kind-cluster?ref=1.0.0"

  name            = "app-nonprod"
  kubeconfig_path = "/Users/me/.kube/devops-lab/app-nonprod.yaml"
  workers         = [{ labels = { pool = "general" } }, { labels = { pool = "general" } }]
  port_mappings   = [{ host_port = 7110, node_port = 30080 }]
}
```

| Input | Default | Description |
|---|---|---|
| `name` | required | Cluster name |
| `kubeconfig_path` | required | Absolute path of the kubeconfig to write |
| `kubernetes_version` | `1.35` | `1.34`, `1.35` or `1.36` |
| `workers` | `[]` | Worker nodes and their labels |
| `port_mappings` | `[]` | NodePorts published on `127.0.0.1` |
| `ca_certificate_path` | `null` | Extra CA the nodes trust when pulling images |

| Output | Description |
|---|---|
| `name`, `kubeconfig_path`, `endpoint` | Basic cluster details |
| `internal_endpoint` | API server URL for other kind clusters |
| `cluster_ca_certificate`, `client_certificate`, `client_key` | Admin credentials (the last two are sensitive) |

## Know before you use it

- Admin credentials end up in the Terraform state. Keep the state private.
- Changing nodes, ports or the version recreates the cluster.
- `ca_certificate_path` only affects image pulls. Pods that call out through the
  proxy need the CA mounted separately.
