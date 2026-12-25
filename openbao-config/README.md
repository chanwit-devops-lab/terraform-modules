# openbao-config

Configures a running OpenBao: a KV store, one login per cluster for External
Secrets, and secrets that are either generated or supplied by the caller.

| Input | Default | Description |
|---|---|---|
| `clusters` | required | API server URL and CA of each cluster that reads secrets |
| `generated_secrets` | `{}` | `<cluster>/<name>` to key lengths; raise `revision` to rotate |
| `supplied_secrets` | `{}` | `<cluster>/<name>` of secrets issued elsewhere, such as an access token; raise `revision` to replace |
| `supplied_values` | `{}` | Keys and values of each supplied secret. Ephemeral |
| `external_secrets` | `external-secrets` in namespace `external-secrets` | Service account that logs in |

A cluster reads only `secret/<cluster>/*`. Values are ephemeral and write-only:
they are not in the state, and changing them needs a new `revision`, not a new
apply. Supplied values must be passed on every plan, even when unchanged.

External Secrets logs in with a token for two audiences, `openbao` and the
cluster's own API server, and needs the `system:auth-delegator` role. OpenBao
uses that same token to ask the cluster whether it is valid.

The caller configures the `vault` provider.
