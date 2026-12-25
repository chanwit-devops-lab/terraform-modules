# Runs against a pretend AWS: it needs no login and creates nothing.
mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
  }
  mock_data "aws_caller_identity" {
    defaults = { account_id = "111122223333" }
  }
  mock_data "aws_region" {
    defaults = { region = "ap-southeast-1" }
  }
}

variables {
  cluster_name = "unit-test"
}

run "names_follow_the_cluster" {
  command = plan

  assert {
    condition     = output.queue_name == "unit-test-karpenter" && output.node_iam_role_name == "unit-test-karpenter-node"
    error_message = "The Karpenter chart and EC2NodeClass refer to these names."
  }
}

run "rejects_a_bad_cluster_name" {
  command         = plan
  expect_failures = [var.cluster_name]
  variables {
    cluster_name = "Bad_Name"
  }
}
