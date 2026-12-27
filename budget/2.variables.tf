variable "name" {
  description = "Budget name."
  type        = string
}

variable "monthly_usd" {
  description = "Usage per month, before credits, that the account should stay under."
  type        = number

  validation {
    condition     = var.monthly_usd > 0
    error_message = "monthly_usd must be more than 0."
  }
}

variable "alert_percentages" {
  description = "Shares of the budget that send an email."
  type        = set(number)
  default     = [50, 100]

  validation {
    condition     = length(var.alert_percentages) >= 1 && length(var.alert_percentages) <= 5
    error_message = "Set 1 to 5 percentages. AWS allows 5 alerts per budget."
  }
}

variable "alert_email" {
  description = "Who gets the alerts."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be an email address."
  }
}
