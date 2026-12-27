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

mock_provider "helm" {}

variables {
  cluster_name  = "unit-test"
  subnet_ids    = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  chart_version = "1.16.0"
  nodes = {
    instance_types = ["m7i-flex.large"]
    max_cpu        = 4
  }
}

run "names_follow_the_cluster" {
  command = plan

  assert {
    condition     = output.queue_name == "unit-test-karpenter" && output.node_iam_role_name == "unit-test-karpenter-node"
    error_message = "AWS and the cluster refer to these names."
  }
}

run "destroy_waits_for_the_nodes" {
  command = plan

  assert {
    condition     = helm_release.node_pool.wait && helm_release.node_pool.timeout >= 1200
    error_message = "Destroy must wait for Karpenter's nodes, or they keep running and keep costing money."
  }
}

run "rejects_no_subnets" {
  command         = plan
  expect_failures = [var.subnet_ids]
  variables {
    subnet_ids = []
  }
}

run "rejects_a_bad_cluster_name" {
  command         = plan
  expect_failures = [var.cluster_name]
  variables {
    cluster_name = "Bad_Name"
  }
}
