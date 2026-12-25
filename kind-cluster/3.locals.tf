locals {
  # Digests published in the kind v0.33.0 release notes.
  node_images = {
    "1.34" = "kindest/node:v1.34.11@sha256:44e222ee2132dab25ff87301682f89eb82c7880ea3a1bf543bfe9708fd08d67d"
    "1.35" = "kindest/node:v1.35.8@sha256:07b2536e30b803ed61d1677a79df6115f798ce64c80f9e22f6ed45afd09323c0"
    "1.36" = "kindest/node:v1.36.4@sha256:099e049362a1526b2db71494e1947aae99bd16290d7c895f2b7ea312e3cbfaed"
  }

  # containerd is a Go program: it trusts every file in /etc/ssl/certs, so a
  # mount is enough and nothing has to be restarted.
  ca_mounts = var.ca_certificate_path == null ? [] : [{
    host_path      = var.ca_certificate_path
    container_path = "/etc/ssl/certs/extra-ca.pem"
  }]
}
