mock_provider "kubernetes" {}
mock_provider "random" {}

run "creates_a_256_bit_key" {
  command = plan

  assert {
    condition     = random_bytes.unseal.length == 32
    error_message = "The static seal needs exactly 32 bytes."
  }

  assert {
    condition     = kubernetes_service_account_v1.admin.automount_service_account_token == false
    error_message = "The administrator token must only exist when requested."
  }
}
