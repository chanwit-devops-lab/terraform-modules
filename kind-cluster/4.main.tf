resource "kind_cluster" "this" {
  name            = var.name
  node_image      = local.node_images[var.kubernetes_version]
  kubeconfig_path = var.kubeconfig_path
  wait_for_ready  = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    node {
      role = "control-plane"

      dynamic "extra_port_mappings" {
        for_each = var.port_mappings
        content {
          container_port = extra_port_mappings.value.node_port
          host_port      = extra_port_mappings.value.host_port
          listen_address = "127.0.0.1"
          protocol       = "TCP"
        }
      }

      dynamic "extra_mounts" {
        for_each = local.ca_mounts
        content {
          host_path      = extra_mounts.value.host_path
          container_path = extra_mounts.value.container_path
          read_only      = true
        }
      }
    }

    dynamic "node" {
      for_each = var.workers
      content {
        role   = "worker"
        labels = node.value.labels

        dynamic "extra_mounts" {
          for_each = local.ca_mounts
          content {
            host_path      = extra_mounts.value.host_path
            container_path = extra_mounts.value.container_path
            read_only      = true
          }
        }
      }
    }
  }
}
