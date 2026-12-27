variable "cluster_name" {
  description = "EKS cluster that Karpenter adds nodes to."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}[a-z0-9]$", var.cluster_name))
    error_message = "cluster_name must be 3-32 characters of lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "service_account" {
  description = "Service account the Karpenter chart runs as."
  type = object({
    namespace = optional(string, "kube-system")
    name      = optional(string, "karpenter")
  })
  default = {}
}

variable "subnet_ids" {
  description = "Private subnets for the nodes Karpenter creates."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 1
    error_message = "List at least one subnet."
  }
}

variable "chart_version" {
  description = "Karpenter chart version."
  type        = string
}

variable "nodes" {
  description = "What Karpenter may add. max_cpu caps the vCPUs of all its nodes together."
  type = object({
    instance_types = list(string)
    max_cpu        = number
  })

  validation {
    condition     = length(var.nodes.instance_types) >= 1 && var.nodes.max_cpu > 0
    error_message = "List at least one instance type and set max_cpu above 0."
  }
}

variable "tags" {
  description = "Tags for every resource."
  type        = map(string)
  default     = {}
}
