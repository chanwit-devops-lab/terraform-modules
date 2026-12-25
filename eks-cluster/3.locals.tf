locals {
  zone_count = length(var.availability_zones)

  # Pods take an address each, so private subnets get four times the public size.
  private_subnets = [for i in range(local.zone_count) : cidrsubnet(var.vpc_cidr, 3, i)]
  public_subnets  = [for i in range(local.zone_count) : cidrsubnet(var.vpc_cidr, 5, i + 28)]

  # Karpenter finds subnets and security groups by this tag.
  discovery_tag = { "karpenter.sh/discovery" = var.name }
}
