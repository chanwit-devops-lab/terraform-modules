# budget

Creates a monthly AWS budget that sends email alerts. Usage is counted before
credits, so alerts arrive while credits still pay the bill.

```hcl
module "budget" {
  source = "git::https://github.com/chanwit-devops-lab/terraform-modules.git//budget?ref=2.0.0"

  name        = "devops-lab-monthly"
  monthly_usd = 20
  alert_email = var.alert_email
}
```

| Input | Default | Description |
|---|---|---|
| `name` | required | Budget name |
| `monthly_usd` | required | Usage per month to stay under |
| `alert_email` | required | Who gets the alerts |
| `alert_percentages` | `[50, 100]` | Shares of the budget that send an email |

| Output | Description |
|---|---|
| `name` | Budget name |

It only sends email. It does not stop anything, and its figures can be 12 hours
old or more. It has never been applied. The tests run against a mocked AWS.
