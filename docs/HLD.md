# High-Level Design (HLD) — Azure New Resource Creation Email Notifier

## 1. Objective & Scope
Automatically email complete resource metadata (address, type, name, resource group, location, tags) whenever any new Azure resource is created via Terraform CI/CD or live Azure control plane events.

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="Azure New Resource Creation Email Notifier HLD &amp; Pipeline Flow" width="100%" />
</p>

```mermaid
flowchart LR
    ARM["Azure Resource Write / Terraform Apply"] --> EG["Azure Event Grid Subscription"]
    ARM --> PLAN["Terraform Plan JSON Output"]
    EG --> WH["Webhook / Logic App Emailer"]
    PLAN --> PARSE["parse-tf-plan.js (Filter actions=create)"]
    PARSE --> HTML["Send-ResourceEmailReport.ps1"]
    HTML --> MAIL["Stakeholder HTML Email Inbox"]
```

## 3. Actors & System Components
- **Azure Resource Manager (Control Plane)**
- **Azure Event Grid Subscription**
- **Terraform Plan JSON Parser**
- **SMTP Mail Relay & Stakeholders**

## 4. Security, Identity & Trust Boundaries
- Event Grid filters `Microsoft.Resources.ResourceWriteSuccess` excluding `deployments/validate` noise.
- CI/CD parser (`parse-tf-plan.js`) strictly reads `tfplan.json` (`actions.includes("create")`) with zero direct Azure credentials required for dry-run reporting.
- Webhook URL and SMTP credentials are marked `sensitive` / injected only via CI secrets.

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> N["Step 1: node tests/run-tests.js"]
    N --> D["Step 2: Send-ResourceEmailReport.ps1 -DryRun"]
    D --> F["Step 3: terraform fmt -check && validate"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/ci.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
