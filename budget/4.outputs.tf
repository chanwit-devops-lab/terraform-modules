output "name" {
  description = "Budget that sends the alerts."
  value       = aws_budgets_budget.this.name
}
