module "cluster" {
  # Consumers pin a tag:
  # source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//kind-cluster?ref=1.0.0"
  source = "../.."

  name            = "example"
  kubeconfig_path = "/tmp/example-kubeconfig.yaml"
  workers         = [{ labels = { pool = "general" } }]
  port_mappings   = [{ host_port = 7110, node_port = 30080 }]
}
