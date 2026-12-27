module "vpc" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-vpc.git?ref=de96717ffa9ef9315ea14687055c0d53f85db5c6" # v6.9.0

  name = var.name
  cidr = var.cidr
  azs  = var.availability_zones

  private_subnets = local.private_subnets
  public_subnets  = local.public_subnets

  enable_nat_gateway     = true
  single_nat_gateway     = !var.nat_gateway_per_zone
  one_nat_gateway_per_az = var.nat_gateway_per_zone

  # Consumers select subnets by tier. Load balancers use the kubernetes.io tags.
  private_subnet_tags = { tier = "private", "kubernetes.io/role/internal-elb" = "1" }
  public_subnet_tags  = { tier = "public", "kubernetes.io/role/elb" = "1" }

  tags = var.tags
}
