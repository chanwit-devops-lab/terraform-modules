mock_provider "vault" {}

variables {
  clusters = {
    devsecops = { kubernetes_host = "https://devsecops:6443", ca_certificate = "ca" }
    app-prod  = { kubernetes_host = "https://app-prod:6443", ca_certificate = "ca" }
  }
  generated_secrets = {
    "devsecops/defectdojo" = { values = { admin = 24, key = 48 } }
  }
}

run "each_cluster_reads_only_its_own_path" {
  command = plan

  variables {
    generated_secrets = {}
  }

  override_resource {
    target          = vault_mount.secret
    values          = { path = "secret" }
    override_during = plan
  }

  assert {
    condition     = strcontains(vault_policy.read["app-prod"].policy, "secret/data/app-prod/*") && !strcontains(vault_policy.read["app-prod"].policy, "devsecops")
    error_message = "A cluster must not read another cluster's secrets."
  }

  assert {
    condition     = vault_kubernetes_auth_backend_config.cluster["devsecops"].disable_local_ca_jwt
    error_message = "OpenBao must not send its own token to other clusters."
  }
}

run "generated_secrets_are_not_read_back" {
  command = plan

  assert {
    condition     = vault_kv_secret_v2.generated["devsecops/defectdojo"].disable_read
    error_message = "Terraform must not read secret values."
  }
}

run "rejects_a_secret_for_an_unknown_cluster" {
  command         = plan
  expect_failures = [var.generated_secrets]

  variables {
    generated_secrets = { "other/app" = { values = { key = 32 } } }
  }
}

run "rejects_short_values" {
  command         = plan
  expect_failures = [var.generated_secrets]

  variables {
    generated_secrets = { "devsecops/app" = { values = { key = 8 } } }
  }
}

run "supplied_secrets_are_not_read_back" {
  command = plan

  variables {
    supplied_secrets = { "app-prod/registry" = { revision = 2 } }
    supplied_values  = { "app-prod/registry" = { token = "example" } }
  }

  assert {
    condition     = vault_kv_secret_v2.supplied["app-prod/registry"].disable_read && vault_kv_secret_v2.supplied["app-prod/registry"].data_json_wo_version == 2
    error_message = "Terraform must write the given revision and never read the value."
  }
}

run "rejects_a_supplied_secret_without_a_value" {
  command         = plan
  expect_failures = [var.supplied_values]

  variables {
    supplied_secrets = { "app-prod/registry" = {} }
  }
}

run "rejects_an_empty_supplied_value" {
  command         = plan
  expect_failures = [var.supplied_values]

  variables {
    supplied_secrets = { "app-prod/registry" = {} }
    supplied_values  = { "app-prod/registry" = { token = "" } }
  }
}

run "rejects_a_supplied_secret_for_an_unknown_cluster" {
  command         = plan
  expect_failures = [var.supplied_secrets]

  variables {
    supplied_secrets = { "other/registry" = {} }
    supplied_values  = { "other/registry" = { token = "example" } }
  }
}
