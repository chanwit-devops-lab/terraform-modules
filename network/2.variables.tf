variable "name" {
  description = "Network name. Consumers find the VPC by it, so keep it stable."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}[a-z0-9]$", var.name))
    error_message = "name must be 3-32 characters of lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "cidr" {
  description = "Address range of the VPC. Networks that may be connected later must not overlap."
  type        = string

  validation {
    condition     = can(cidrhost(var.cidr, 0)) && try(tonumber(split("/", var.cidr)[1]) <= 18, false)
    error_message = "cidr must be a valid IPv4 range of /18 or larger."
  }
}

variable "availability_zones" {
  description = "Zones to create subnets in."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2 && length(var.availability_zones) <= 3
    error_message = "EKS needs at least 2 zones, and this module supports up to 3."
  }
}

variable "nat_gateway_per_zone" {
  description = "Create a NAT gateway in every zone instead of one. Survives losing a zone, and each gateway costs money every hour."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags for every resource."
  type        = map(string)
  default     = {}
}
