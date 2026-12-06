# Azure New Resource Creation Email Notifier

Tracks every newly provisioned Azure resource and emails a structured summary table to operations/FinOps stakeholders.

It covers two paths:
- **Out-of-band / Portal / CLI creations:** An Azure **Event Grid** subscription (`Microsoft.Resources.ResourceWriteSuccess`) deployed via Terraform forwards write events (excluding validation calls) to a Logic App / webhook emailer.
- **Terraform CI/CD deployments:** `scripts/parse-tf-plan.js` filters `terraform show -json` for `actions: ["create"]` and `scripts/Send-ResourceEmailReport.ps1` formats and sends an HTML table via SMTP.

## Repository Layout

```text
.
├── .github/workflows/ci.yml
├── azure-pipelines.yml
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
├── scripts/
│   ├── Send-ResourceEmailReport.ps1
│   └── parse-tf-plan.js
├── terraform/
│   ├── main.tf
│   ├── outputs.tf
│   ├── variables.tf
│   └── versions.tf
└── tests/
    ├── run-tests.js
    └── sample-plan.json
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    ARM["Azure Control Plane Write"] --> EG["Event Grid Subscription"]
    EG --> WH["Logic App / Email Webhook"]
    TF["Terraform Plan JSON"] --> JS["parse-tf-plan.js"]
    JS --> PS["Send-ResourceEmailReport.ps1"]
    PS --> MAIL["HTML Email via SMTP (587)"]
```

## Quick Test Locally

```powershell
node tests/run-tests.js
./scripts/Send-ResourceEmailReport.ps1 -PlanJsonPath tests/sample-plan.json -DryRun
```

## Step-by-Step Execution Guide

### Prerequisites
- **Node.js** `20+`
- **Terraform** `>= 1.6.0`
- **PowerShell** `7+` / `5.1`
- **Azure CLI** (`az`) & SMTP credentials for live email dispatch

### Execution Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/azure-resource-creation-email-notifier.git
   cd azure-resource-creation-email-notifier
   ```

2. **Run Node.js parser unit tests & syntax checks**
   ```bash
   node --check scripts/parse-tf-plan.js
   node tests/run-tests.js
   ```

3. **Test HTML email report generation against the sample plan (Dry-Run)**
   ```powershell
   ./scripts/Send-ResourceEmailReport.ps1 -PlanJsonPath "./tests/sample-plan.json" -DryRun
   ```

4. **Format, initialize, and validate Parent + Child Terraform modules**
   ```bash
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   ```

5. **Generate a real Terraform plan JSON against your Azure subscription**
   ```bash
   az login
   terraform -chdir=terraform plan -out=tfplan
   terraform -chdir=terraform show -json tfplan > terraform/tfplan.json
   node scripts/parse-tf-plan.js terraform/tfplan.json
   ```

6. **Apply infrastructure & send Live email notification**
   ```powershell
   terraform -chdir=terraform apply tfplan
   $env:SMTP_SERVER     = "smtp.office365.com"
   $env:SMTP_USER       = "alerts@company.com"
   $env:SMTP_PASSWORD   = "<smtp-password>"
   $env:NOTIFY_EMAIL_TO = "cloud-admins@company.com"
   ./scripts/Send-ResourceEmailReport.ps1 -PlanJsonPath "./terraform/tfplan.json"
   ```

7. **CI/CD Automation & Teardown**
   - CI workflows: [.github/workflows/ci.yml](./.github/workflows/ci.yml) and [azure-pipelines.yml](./azure-pipelines.yml).
   - Destroy resources when done: `terraform -chdir=terraform destroy`.

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`eventgrid_notifier`, `linux_vm`, `log_analytics`, `network`, `resource_group`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
