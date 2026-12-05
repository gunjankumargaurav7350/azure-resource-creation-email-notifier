# Low-Level Design (LLD) — Azure New Resource Creation Email Notifier

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `terraform/main.tf` | Deploys `azurerm_resource_group`, `azurerm_log_analytics_workspace`, and subscription-scoped `azurerm_eventgrid_event_subscription` for `Microsoft.Resources.ResourceWriteSuccess`. |
| `scripts/parse-tf-plan.js` | Node.js parser exporting `extractCreatedResources(planJson)` to isolate newly created resources from Terraform JSON plans. |
| `scripts/Send-ResourceEmailReport.ps1` | Generates an HTML table summarizing every created resource and dispatches via `System.Net.Mail.SmtpClient` (supports `-DryRun`). |
| `tests/sample-plan.json` & `tests/run-tests.js` | Automated Node.js assertion tests verifying parser accuracy on multi-resource plans. |

## 2. Detailed Execution Sequence (LLD)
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

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Node 20 & TF 1.14.7 Setup | Fails build immediately on non-zero exit code |
| Stage 2 | run-tests.js Unit Tests | Fails build immediately on non-zero exit code |
| Stage 3 | Email Report Dry-Run | Fails build immediately on non-zero exit code |
| Stage 4 | TF fmt & validate | Fails build immediately on non-zero exit code |
| Stage 5 | SMTP Email Dispatch | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/ci.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
