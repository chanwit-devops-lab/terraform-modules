variable "name" {
  description = "Cluster name. Also names the node containers and the kubeconfig context (kind-<name>)."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}[a-z0-9]$", var.name))
    error_message = "name must be 3-32 characters of lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "kubernetes_version" {
  description = "Kubernetes minor version. Each one maps to a node image pinned by digest in 3.locals.tf."
  type        = string
  default     = "1.35"

  validation {
    condition     = contains(keys(local.node_images), var.kubernetes_version)
    error_message = "kubernetes_version must be one of: ${join(", ", keys(local.node_images))}."
  }
}

variable "workers" {
  description = "Worker nodes to create. Leave empty to run workloads on the control plane."
  type = list(object({
    labels = optional(map(string), {})
  }))
  default = []

  validation {
    condition     = length(var.workers) <= 5
    error_message = "At most 5 workers: every node shares the same machine."
  }
}

variable "port_mappings" {
  description = "NodePorts published on the host. They always bind to 127.0.0.1."
  type = list(object({
    host_port = number
    node_port = number
  }))
  default = []

  validation {
    condition     = alltrue([for p in var.port_mappings : p.node_port >= 30000 && p.node_port <= 32767])
    error_message = "node_port must be in the Kubernetes NodePort range, 30000-32767."
  }

  validation {
    condition     = alltrue([for p in var.port_mappings : p.host_port >= 1024 && p.host_port <= 65535])
    error_message = "host_port must be between 1024 and 65535."
  }
}

variable "kubeconfig_path" {
  description = "Absolute path of the kubeconfig file to write. Use one file per cluster so the default kubeconfig is never changed."
  type        = string

  validation {
    condition     = startswith(var.kubeconfig_path, "/")
    error_message = "kubeconfig_path must be absolute."
  }
}

variable "ca_certificate_path" {
  description = "Absolute path of an extra CA (PEM) the nodes must trust when pulling images, such as a TLS-inspecting proxy. Null when not needed."
  type        = string
  default     = null

  validation {
    condition     = var.ca_certificate_path == null ? true : fileexists(var.ca_certificate_path)
    error_message = "ca_certificate_path does not point to an existing file."
  }
}
