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
  name              = "unit-test"
  vpc_id            = "vpc-0123456789abcdef0"
  subnet_ids        = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  api_allowed_cidrs = ["203.0.113.10/32"]
}

run "joins_the_given_network" {
  command = plan

  assert {
    condition     = output.name == "unit-test"
    error_message = "Consumers look the cluster up by this name."
  }
}

run "rejects_a_public_api_server" {
  command         = plan
  expect_failures = [var.api_allowed_cidrs]
  variables {
    api_allowed_cidrs = ["0.0.0.0/0"]
  }
}

run "rejects_a_single_subnet" {
  command         = plan
  expect_failures = [var.subnet_ids]
  variables {
    subnet_ids = ["subnet-0123456789abcdef0"]
  }
}
