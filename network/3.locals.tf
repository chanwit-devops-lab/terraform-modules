locals {
  zone_count = length(var.availability_zones)

  # Pods take an address each, so private subnets get four times the public size.
  private_subnets = [for i in range(local.zone_count) : cidrsubnet(var.cidr, 3, i)]
  public_subnets  = [for i in range(local.zone_count) : cidrsubnet(var.cidr, 5, i + 28)]
}
