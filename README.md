# Azure New Resource Creation Email Notifier

Automatically sends an **HTML email with complete resource details** whenever any new Azure resource is created — combining:
1. **Azure Event Grid Subscription** (`Microsoft.Resources.ResourceWriteSuccess`) deployed via Terraform to capture real-time resource creations across the subscription (Portal, CLI, ARM, or Terraform).
2. **CI/CD Terraform Plan/Apply Parser (`parse-tf-plan.js` + `Send-ResourceEmailReport.ps1`)** that extracts every newly created resource (`actions: ["create"]`), formats resource type, name, location, tags, and subscription, and emails stakeholders via SMTP.

## Architecture
```
[ New Azure Resource Created (Portal / CLI / Terraform) ]
           |
           +--> [ Azure Event Grid System Topic ] ---> [ Webhook / Logic App / Email ]
           |
           `--> [ Terraform Plan JSON Parser ] ---> [ HTML Email Report via SMTP ]
```

## Local Test
```powershell
node scripts/parse-tf-plan.js tests/sample-plan.json
pwsh ./scripts/Send-ResourceEmailReport.ps1 -PlanJsonPath tests/sample-plan.json -DryRun
```

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="Azure New Resource Creation Email Notifier Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Automatically email complete resource metadata (address, type, name, resource group, location, tags) whenever any new Azure resource is created via Terraform CI/CD or live Azure control plane events.

```mermaid
flowchart LR
    ARM["Azure Resource Write / Terraform Apply"] --> EG["Azure Event Grid Subscription"]
    ARM --> PLAN["Terraform Plan JSON Output"]
    EG --> WH["Webhook / Logic App Emailer"]
    PLAN --> PARSE["parse-tf-plan.js (Filter actions=create)"]
    PARSE --> HTML["Send-ResourceEmailReport.ps1"]
    HTML --> MAIL["Stakeholder HTML Email Inbox"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> N["Step 1: node tests/run-tests.js"]
    N --> D["Step 2: Send-ResourceEmailReport.ps1 -DryRun"]
    D --> F["Step 3: terraform fmt -check && validate"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `terraform/main.tf` | Deploys `azurerm_resource_group`, `azurerm_log_analytics_workspace`, and subscription-scoped `azurerm_eventgrid_event_subscription` for `Microsoft.Resources.ResourceWriteSuccess`. |
| `scripts/parse-tf-plan.js` | Node.js parser exporting `extractCreatedResources(planJson)` to isolate newly created resources from Terraform JSON plans. |
| `scripts/Send-ResourceEmailReport.ps1` | Generates an HTML table summarizing every created resource and dispatches via `System.Net.Mail.SmtpClient` (supports `-DryRun`). |
| `tests/sample-plan.json` & `tests/run-tests.js` | Automated Node.js assertion tests verifying parser accuracy on multi-resource plans. |

```mermaid
sequenceDiagram
    autonumber
    participant TF as Terraform Plan/Apply
    participant JS as scripts/parse-tf-plan.js
    participant PS as Send-ResourceEmailReport.ps1
    participant SMTP as SMTP Server
    TF->>JS: Pass tfplan.json
    JS->>JS: Filter resource_changes where change.actions includes "create"
    JS-->>PS: JSON { count, created: [address, type, name, resourceGroup, location, tags] }
    PS->>PS: Build HTML <table> report with timestamp
    alt DryRun or Missing SMTP
        PS-->>PS: Print HTML preview cleanly
    else Live SMTP Configured
        PS->>SMTP: Send MailMessage (SSL port 587)
    end
```
