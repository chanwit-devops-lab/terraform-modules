variable "clusters" {
  description = "Clusters whose External Secrets may read secrets, keyed by cluster name. Each one reads only secret/<cluster>/*."
  type = map(object({
    kubernetes_host = string
    ca_certificate  = string
  }))

  validation {
    condition     = alltrue([for c in var.clusters : startswith(c.kubernetes_host, "https://")])
    error_message = "kubernetes_host must start with https://."
  }
}

variable "generated_secrets" {
  description = "Secrets to fill with random values, keyed by <cluster>/<name>. values maps each key to its length. Raise revision to generate new values."
  type = map(object({
    revision = optional(number, 1)
    values   = map(number)
  }))
  default = {}

  validation {
    condition     = alltrue([for name in keys(var.generated_secrets) : contains(keys(var.clusters), split("/", name)[0])])
    error_message = "Every secret name must start with the name of a cluster in var.clusters."
  }

  validation {
    condition     = alltrue(flatten([for s in var.generated_secrets : [for length in values(s.values) : length >= 16]]))
    error_message = "Generated values must have at least 16 characters."
  }
}

variable "supplied_secrets" {
  description = "Secrets whose values come from supplied_values, keyed by <cluster>/<name>. Raise revision to write new values."
  type = map(object({
    revision = optional(number, 1)
  }))
  default = {}

  validation {
    condition     = alltrue([for name in keys(var.supplied_secrets) : contains(keys(var.clusters), split("/", name)[0])])
    error_message = "Every secret name must start with the name of a cluster in var.clusters."
  }

  validation {
    condition     = length(setintersection(keys(var.supplied_secrets), keys(var.generated_secrets))) == 0
    error_message = "A secret is either generated or supplied, not both."
  }
}

variable "supplied_values" {
  description = "Keys and values of each secret in supplied_secrets. Never stored in the state or a plan."
  type        = map(map(string))
  default     = {}
  ephemeral   = true
  sensitive   = true

  validation {
    condition     = alltrue([for name in keys(var.supplied_secrets) : contains(keys(var.supplied_values), name)])
    error_message = "supplied_values must have an entry for every secret in supplied_secrets."
  }

  validation {
    condition     = alltrue(flatten([for secret in var.supplied_values : [for value in values(secret) : trimspace(value) != ""]]))
    error_message = "Supplied values must not be empty."
  }
}

variable "external_secrets" {
  description = "Service account External Secrets uses in every cluster."
  type = object({
    namespace       = string
    service_account = string
  })
  default = {
    namespace       = "external-secrets"
    service_account = "external-secrets"
  }
}
