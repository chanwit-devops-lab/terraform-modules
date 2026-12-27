# Runs against a pretend AWS: it needs no login and creates nothing.
mock_provider "aws" {}

variables {
  name               = "unit-test"
  cidr               = "10.40.0.0/16"
  availability_zones = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
}

run "defaults" {
  command = plan

  assert {
    condition     = length(module.vpc.natgw_ids) == 1
    error_message = "Expected one shared NAT gateway by default."
  }

  assert {
    condition     = length(distinct(concat(local.private_subnets, local.public_subnets))) == 6
    error_message = "Expected three private and three public subnets with different ranges."
  }

  assert {
    condition     = local.private_subnets[0] == "10.40.0.0/19" && local.public_subnets[2] == "10.40.240.0/21"
    error_message = "Subnet ranges changed. That would replace the subnets of a running network."
  }

  assert {
    condition     = alltrue([for s in module.vpc.private_subnet_objects : s.tags["tier"] == "private"])
    error_message = "Consumers find the private subnets by this tag."
  }
}

run "one_nat_gateway_per_zone" {
  command = plan

  variables {
    nat_gateway_per_zone = true
  }

  assert {
    condition     = length(module.vpc.natgw_ids) == 3
    error_message = "Expected a NAT gateway in each of the three zones."
  }
}

run "rejects_a_single_zone" {
  command         = plan
  expect_failures = [var.availability_zones]
  variables {
    availability_zones = ["ap-southeast-1a"]
  }
}

run "rejects_a_small_network" {
  command         = plan
  expect_failures = [var.cidr]
  variables {
    cidr = "10.40.0.0/24"
  }
}
