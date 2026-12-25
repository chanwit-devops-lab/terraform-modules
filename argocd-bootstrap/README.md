# argocd-bootstrap

Installs Argo CD, registers the clusters it deploys to and creates the root
Application. From then on Argo CD manages itself from the gitops repo, so
Terraform ignores later changes to the chart version and values.

| Input | Default | Description |
|---|---|---|
| `chart_version`, `apps_chart_version` | required | Charts for the first install |
| `node_port` | required | NodePort of the UI |
| `gitops_repo_url` | required | Public repository with the desired state |
| `gitops_revision`, `gitops_path` | `main`, `bootstrap` | What the root Application follows |
| `clusters` | required | Destinations and labels; `server = null` is the local one |
| `cluster_credentials` | `{}` | PEM credentials of the remote clusters (sensitive) |
| `ca_bundle` | `null` | Full CA bundle for networks with a TLS-inspecting proxy |

The caller configures the `helm` and `kubernetes` providers. The UI is served
over plain HTTP, so only publish the NodePort on loopback.
