# Low-Level Design — Azure Resource Creation Email Notifier

## Terraform Resources (`terraform/main.tf`)
- `azurerm_resource_group.notifier` — hosts audit and Event Grid components.
- `azurerm_log_analytics_workspace.audit` — `PerGB2018` SKU, 30-day retention.
- `azurerm_eventgrid_event_subscription.resource_created` — listens on `data.azurerm_subscription.current.id` for `Microsoft.Resources.ResourceWriteSuccess`.

## Parser & Emailer Interface
### `scripts/parse-tf-plan.js`
Reads `tfplan.json`, inspects `resource_changes[]`, keeps entries where `change.actions` includes `"create"`, and emits JSON:
```json
{
  "count": 2,
  "created": [
    { "address": "azurerm_resource_group.app", "type": "azurerm_resource_group", "name": "rg-payments-prod", "location": "centralindia", "resourceGroup": "N/A", "tags": {} }
  ]
}
```

### `scripts/Send-ResourceEmailReport.ps1`
- **Parameters:** `-PlanJsonPath` (required), `-SmtpServer`, `-SmtpPort` (587), `-SmtpUser`, `-SmtpPassword`, `-EmailTo`, `-DryRun`.
- Exits `0` immediately if `count == 0`; prints HTML output instead of sending mail when `-DryRun` is set or SMTP settings are omitted.

## Execution Sequence
```mermaid
sequenceDiagram
    autonumber
    participant TF as Terraform Plan JSON
    participant JS as parse-tf-plan.js
    participant PS as Send-ResourceEmailReport.ps1
    participant SMTP as SMTP Relay
    TF->>JS: tests/sample-plan.json
    JS-->>PS: JSON list of created resources
    PS->>PS: Render HTML table with tags & timestamp
    alt DryRun / No SMTP env
        PS-->>PS: Log preview to stdout
    else Live SMTP
        PS->>SMTP: Deliver SSL mail to NOTIFY_EMAIL_TO
    end
```
