locals {
  generated_values = merge([
    for name, secret in var.generated_secrets : {
      for key, length in secret.values : "${name}/${key}" => length
    }
  ]...)
}
