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

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`eventgrid_notifier`, `linux_vm`, `log_analytics`, `network`, `resource_group`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
