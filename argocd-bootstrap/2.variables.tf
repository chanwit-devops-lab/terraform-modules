variable "chart_version" {
  description = "argo-cd chart version for the first install. Argo CD manages its own version afterwards."
  type        = string
}

variable "apps_chart_version" {
  description = "argocd-apps chart version, used only to create the root Application."
  type        = string
}

variable "node_port" {
  description = "NodePort for the Argo CD UI."
  type        = number

  validation {
    condition     = var.node_port >= 30000 && var.node_port <= 32767
    error_message = "node_port must be in the Kubernetes NodePort range, 30000-32767."
  }
}

variable "gitops_repo_url" {
  description = "HTTPS URL of the public repository that holds the desired state."
  type        = string

  validation {
    condition     = startswith(var.gitops_repo_url, "https://")
    error_message = "gitops_repo_url must start with https://."
  }
}

variable "gitops_revision" {
  description = "Branch or tag the root Application follows."
  type        = string
  default     = "main"
}

variable "gitops_path" {
  description = "Directory the root Application syncs."
  type        = string
  default     = "bootstrap"
}

variable "clusters" {
  description = "Clusters Argo CD deploys to, keyed by the name used as the destination. Leave server null for the cluster Argo CD runs in."
  type = map(object({
    server = optional(string)
    labels = optional(map(string), {})
  }))

  validation {
    condition     = length([for c in var.clusters : c if c.server == null]) == 1
    error_message = "Exactly one cluster must have a null server: the one Argo CD runs in."
  }
}

variable "cluster_credentials" {
  description = "PEM credentials of every remote cluster, keyed like var.clusters."
  type = map(object({
    ca_certificate     = string
    client_certificate = string
    client_key         = string
  }))
  default   = {}
  sensitive = true
}

variable "ca_bundle" {
  description = "Full PEM bundle (public roots plus any proxy CA) for outgoing TLS. Null uses the bundle in the image."
  type        = string
  default     = null
}
