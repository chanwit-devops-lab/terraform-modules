mock_provider "kind" {}

variables {
  name            = "unit-test"
  kubeconfig_path = "/tmp/unit-test.yaml"
}

run "defaults_to_a_single_control_plane" {
  command = plan

  assert {
    condition     = length(kind_cluster.this.kind_config[0].node) == 1
    error_message = "Expected only a control-plane node."
  }

  assert {
    condition     = strcontains(kind_cluster.this.node_image, "@sha256:")
    error_message = "Node image must be pinned by digest."
  }
}

run "adds_workers_ports_and_ca" {
  command = plan

  variables {
    workers             = [{ labels = { pool = "general" } }, {}]
    port_mappings       = [{ host_port = 7110, node_port = 30080 }]
    ca_certificate_path = "tests/fixtures/ca.txt"
  }

  assert {
    condition     = length(kind_cluster.this.kind_config[0].node) == 3
    error_message = "Expected one control plane and two workers."
  }

  assert {
    condition     = kind_cluster.this.kind_config[0].node[0].extra_port_mappings[0].listen_address == "127.0.0.1"
    error_message = "Ports must only be published on loopback."
  }

  assert {
    condition     = alltrue([for n in kind_cluster.this.kind_config[0].node : length(n.extra_mounts) == 1])
    error_message = "Every node must trust the extra CA."
  }
}

run "rejects_unknown_kubernetes_version" {
  command         = plan
  expect_failures = [var.kubernetes_version]
  variables {
    kubernetes_version = "1.20"
  }
}

run "rejects_port_outside_nodeport_range" {
  command         = plan
  expect_failures = [var.port_mappings]
  variables {
    port_mappings = [{ host_port = 7110, node_port = 80 }]
  }
}

run "rejects_missing_ca_file" {
  command         = plan
  expect_failures = [var.ca_certificate_path]
  variables {
    ca_certificate_path = "/does/not/exist.pem"
  }
}
