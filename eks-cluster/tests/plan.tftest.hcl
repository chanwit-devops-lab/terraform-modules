# Runs against a pretend AWS: it needs no login and creates nothing.
mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
  }
  mock_data "aws_caller_identity" {
    defaults = { account_id = "111122223333", arn = "arn:aws:iam::111122223333:user/test" }
  }
  mock_data "aws_iam_session_context" {
    defaults = { issuer_arn = "arn:aws:iam::111122223333:user/test" }
  }
}
mock_provider "tls" {}
mock_provider "time" {}
mock_provider "cloudinit" {}
mock_provider "null" {}

variables {
  name               = "unit-test"
  availability_zones = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
  api_allowed_cidrs  = ["203.0.113.10/32"]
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
    error_message = "Subnet ranges changed. That would replace the subnets of a running cluster."
  }

  assert {
    condition     = local.discovery_tag["karpenter.sh/discovery"] == "unit-test"
    error_message = "Karpenter finds the network by this tag."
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

run "rejects_a_public_api_server" {
  command         = plan
  expect_failures = [var.api_allowed_cidrs]
  variables {
    api_allowed_cidrs = ["0.0.0.0/0"]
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
  expect_failures = [var.vpc_cidr]
  variables {
    vpc_cidr = "10.40.0.0/24"
  }
}
