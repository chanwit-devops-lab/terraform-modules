variable "name" {
  description = "Cluster name. Also names the VPC."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}[a-z0-9]$", var.name))
    error_message = "name must be 3-32 characters of lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "kubernetes_version" {
  description = "EKS minor version."
  type        = string
  default     = "1.35"

  validation {
    condition     = contains(["1.35", "1.36", "1.37"], var.kubernetes_version)
    error_message = "kubernetes_version must be 1.35, 1.36 or 1.37. Older versions cost extra for extended support."
  }
}

variable "vpc_cidr" {
  description = "Address range of the VPC."
  type        = string
  default     = "10.40.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && try(tonumber(split("/", var.vpc_cidr)[1]) <= 18, false)
    error_message = "vpc_cidr must be a valid IPv4 range of /18 or larger."
  }
}

variable "availability_zones" {
  description = "Zones to spread the nodes over."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2 && length(var.availability_zones) <= 3
    error_message = "EKS needs at least 2 zones, and this module supports up to 3."
  }
}

variable "api_allowed_cidrs" {
  description = "Public addresses that may reach the API server, such as [\"203.0.113.10/32\"]."
  type        = list(string)

  validation {
    condition     = length(var.api_allowed_cidrs) > 0 && alltrue([for c in var.api_allowed_cidrs : can(cidrhost(c, 0)) && !endswith(c, "/0")])
    error_message = "List at least one valid range. Opening the API server to the whole internet is not allowed."
  }
}

variable "nat_gateway_per_zone" {
  description = "Create a NAT gateway in every zone instead of one. Survives losing a zone, and each gateway costs money every hour."
  type        = bool
  default     = false
}

variable "system_nodes" {
  description = "Fixed node group for cluster components such as Karpenter. Karpenter adds nodes for everything else."
  type = object({
    instance_types = optional(list(string), ["m7i-flex.large"])
    size           = optional(number, 2)
  })
  default = {}

  validation {
    condition     = var.system_nodes.size >= 1 && var.system_nodes.size <= 5
    error_message = "system_nodes.size must be between 1 and 5."
  }
}

variable "tags" {
  description = "Tags for every resource."
  type        = map(string)
  default     = {}
}
