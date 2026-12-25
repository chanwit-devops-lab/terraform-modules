# openbao-bootstrap

Creates what OpenBao needs before its first start and what must not be in Git:
the namespace, the unseal key and the administrator service account.

| Input | Default | Description |
|---|---|---|
| `namespace` | `openbao` | Namespace OpenBao runs in |
| `admin_service_account` | `openbao-admin` | Who may log in as administrator |

The unseal key is also in the Terraform state, so protect that file. Destroying
this module makes existing OpenBao data unreadable.
