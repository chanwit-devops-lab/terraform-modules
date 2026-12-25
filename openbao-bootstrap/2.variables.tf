variable "namespace" {
  description = "Namespace OpenBao runs in."
  type        = string
  default     = "openbao"
}

variable "admin_service_account" {
  description = "Service account that may log in to OpenBao as administrator."
  type        = string
  default     = "openbao-admin"
}
